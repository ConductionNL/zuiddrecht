#!/bin/sh
# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Installs Nextcloud and loads the Zuiddrecht demo, once, for the snapshot.
# Runs as root in a container of the image's `apps` stage that shares the
# network namespace of a postgres container, so the database is on localhost.
set -eu

cd /usr/src/nextcloud
occ() { setpriv --reuid=www-data --regid=www-data --init-groups php occ "$@"; }

occ maintenance:install -n \
    --database=pgsql --database-host=localhost --database-name=nextcloud \
    --database-user=nextcloud --database-pass=zuiddrecht \
    --admin-user=admin --admin-pass=admin \
    --data-dir=/usr/src/nextcloud/data

occ app:enable thematiq
occ app:enable launchpad
occ app:enable integration_openproject
occ app:enable user_oidc
# Case management and customer contact, both on OpenRegister. Enabled before
# the demo boards load, so their widgets and tiles are placed.
occ app:enable openregister
occ app:enable dossiq
occ app:enable pipelinq
occ app:disable firstrunwizard
occ background:cron

# English by default; every user can switch to Dutch in their personal settings.
occ config:system:set default_language --value=en
occ config:system:set default_locale --value=en_GB
occ config:system:set default_phone_region --value=NL
occ config:system:set defaultapp --value=launchpad

occ thematiq:theme:set zuiddrecht --sync-core

# Demo users, groups and the boards of identity.conduction.nl/screens, in
# every language the seed ships: each user reads them in their own language.
occ launchpad:demo:load --retire-showcases

# The demo cases and customer contacts the apps ship. The cases go to the
# Zuiddrecht team in build.sh; the permits team works the customer side too.
occ dossiq:demo:seed
occ pipelinq:demo:seed
for group in dossiq-medewerkers behandelaars sales klantcontact; do
    for user in pieter marieke sanne; do
        occ group:adduser "$group" "$user"
    done
done


# OpenProject runs next to Nextcloud on localhost, which Nextcloud otherwise refuses to call.
occ config:system:set allow_local_remote_servers --value=true --type=boolean
# Keycloak runs on plain http on localhost. The provider itself is registered
# on the first start: user_oidc encrypts its client secret with the instance secret.
occ config:app:set user_oidc allow_insecure_http --value=1 --type=boolean --lazy

occ maintenance:update:htaccess
