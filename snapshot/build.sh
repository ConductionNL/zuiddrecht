#!/bin/sh
# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Installs the demo once and writes the result to snapshot/out: the database
# as SQL (Nextcloud and OpenProject) and the Nextcloud config, data directory
# and .htaccess. None of it depends on the CPU architecture, so one snapshot
# feeds amd64 and arm64.
#
# The three containers share one network namespace, so Nextcloud and
# OpenProject reach each other on the same localhost addresses a browser uses
# when the demo runs with its default ports.
set -eu

cd "$(dirname "$0")/.."
out=snapshot/out
nc_url=http://localhost:8080
op_url=http://localhost:8081
password='Zuiddrecht-demo-2026!'
openproject_image=$(sed -n 's/^ *image: \(openproject\/openproject:.*\)$/\1/p' docker-compose.yml)
pg=
nc=
op=
# KEEP=1 leaves the containers running after a failure, to look inside.
cleanup() {
    if [ $? -ne 0 ] && [ "${KEEP:-}" = 1 ]; then
        echo "Kept: pg=$pg nc=$nc op=$op" >&2
        return
    fi
    docker rm -f $pg $nc $op >/dev/null 2>&1 || true
}
trap cleanup EXIT

# BUILD_FLAGS: the build arguments of the Image workflow's pins, when any are set.
# shellcheck disable=SC2086
docker build --target apps ${BUILD_FLAGS:-} -t zuiddrecht-apps .

pg=$(docker run -d -e POSTGRES_DB=nextcloud -e POSTGRES_USER=nextcloud \
    -e POSTGRES_PASSWORD=zuiddrecht postgres:17-alpine)
until docker exec "$pg" pg_isready -q -h localhost -U nextcloud -d nextcloud; do sleep 1; done
docker exec "$pg" psql -q -U nextcloud -d postgres \
    -c "CREATE ROLE openproject LOGIN PASSWORD 'zuiddrecht'" \
    -c "CREATE DATABASE openproject OWNER openproject"

# Migrating and seeding OpenProject takes minutes; Nextcloud installs meanwhile.
op=$(docker run -d --network "container:$pg" \
    -e DATABASE_URL=postgres://openproject:zuiddrecht@localhost/openproject \
    -e SECRET_KEY_BASE=snapshot-only -e PORT=8081 \
    -e OPENPROJECT_HOST__NAME=localhost:8081 -e OPENPROJECT_HTTPS=false \
    -e OPENPROJECT_DEFAULT__LANGUAGE=en \
    -e OPENPROJECT_SEED__ADMIN__USER__PASSWORD__RESET=false \
    -e OPENPROJECT_SSRF__PROTECTION__IP__ALLOWLIST=127.0.0.1/32,::1/128 \
    "$openproject_image" bash -c './docker/prod/seeder && exec ./docker/prod/web')

nc=$(docker create --network "container:$pg" --entrypoint sleep zuiddrecht-apps infinity)
docker cp snapshot/seed.sh "$nc":/seed.sh
docker cp snapshot/openproject/link.php "$nc":/link.php
docker cp snapshot/openproject/tokens.php "$nc":/tokens.php
docker start "$nc" >/dev/null
docker exec "$nc" /seed.sh

# Serve Nextcloud on the port OpenProject knows it by.
docker exec "$nc" sh -c 'echo "Listen 8080" > /etc/apache2/conf-enabled/zuiddrecht-port.conf && apache2ctl start'
occ() { docker exec -u www-data "$nc" php occ "$@"; }

until docker exec "$nc" curl -fs "$op_url/health_checks/default" >/dev/null 2>&1; do
    if [ "$(docker inspect -f '{{.State.Running}}' "$op")" != true ]; then
        docker logs --tail 50 "$op" >&2
        exit 1
    fi
    sleep 5
done

users=$(occ user:list --info --output=json | docker exec -i "$nc" php -r '
    $users = [];
    foreach (json_decode(stream_get_contents(STDIN), true) as $id => $info) {
        // People have an email address; admin and the service accounts of the apps have none.
        if ($id !== "admin" && ($info["email"] ?? "") !== "") {
            $users[] = ["id" => $id, "name" => $info["display_name"], "email" => $info["email"]];
        }
    }
    echo json_encode($users);')
echo "$users" | docker exec -i "$op" sh -c 'cat > /tmp/users.json'
docker cp snapshot/openproject/seed.rb "$op":/tmp/seed.rb
docker cp snapshot/openproject/tokens.rb "$op":/tmp/tokens.rb
docker exec "$op" bundle exec rails runner /tmp/seed.rb /tmp/users.json "$password"

docker exec -u www-data "$nc" php /link.php "$nc_url" "$op_url" "$(docker exec "$op" cat /tmp/apikey)"
logins=$(echo "$users" | docker exec -i "$nc" php -r 'foreach (json_decode(stream_get_contents(STDIN), true) as $u) { echo $u["id"], " "; }')
# shellcheck disable=SC2086
docker exec "$op" bundle exec rails runner /tmp/tokens.rb $logins | tail -n 1 \
    | docker exec -i -u www-data "$nc" php /tokens.php

docker exec "$pg" psql -q -U openproject -d openproject \
    -c 'CREATE TABLE zuiddrecht_demo (baked date NOT NULL)' \
    -c 'INSERT INTO zuiddrecht_demo VALUES (current_date)'

docker exec "$nc" apache2ctl stop
# The requests above recreate the Web Push keys, encrypted with the instance
# secret; the notifications app makes new ones in each container.
occ config:app:delete notifications webpush_vapid_pubkey
occ config:app:delete notifications webpush_vapid_privkey
# OpenRegister's tenant keys, which hold its audit chain key, are encrypted
# with the instance secret too. Without them OpenRegister starts a new chain.
occ config:app:delete openregister audit_chain_keyed_from
docker exec "$pg" psql -q -U nextcloud -d nextcloud -c 'DELETE FROM oc_openregister_tenant_keys'
occ config:system:set dbhost --value=db
docker stop "$op" >/dev/null

rm -rf "$out"
mkdir -p "$out"
docker cp "$nc":/usr/src/nextcloud/config/config.php "$out/config.php"
docker cp "$nc":/usr/src/nextcloud/data "$out/data"
rm -f "$out/data/nextcloud.log"
docker cp "$nc":/usr/src/nextcloud/.htaccess "$out/.htaccess"
{
    docker exec "$pg" pg_dumpall -U nextcloud --roles-only | grep -vx 'CREATE ROLE nextcloud;'
    docker exec "$pg" pg_dump -U nextcloud --create nextcloud
    docker exec "$pg" pg_dump -U nextcloud --create openproject
} > "$out/db.sql"

if grep -q 'Encryption\$' "$out/db.sql"; then
    echo "The snapshot holds values encrypted with the instance secret." >&2
    exit 1
fi
echo "Snapshot written to $out."
