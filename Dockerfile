# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Nextcloud with thematiq, launchpad, OpenRegister, OpenCatalogi, dossiq,
# pipelinq, Calendar, Mail and the OpenProject integration, installed and seeded at build time so a demo starts
# in seconds. Run snapshot/build.sh first: it installs the demo
# once from the `apps` stage and writes the result to snapshot/out.
#
#   docker build --target db -t ghcr.io/conductionnl/zuiddrecht-db .
#   docker build -t ghcr.io/conductionnl/zuiddrecht .

ARG NEXTCLOUD_VERSION=34.0.6-apache

FROM --platform=$BUILDPLATFORM node:22.23.5-bookworm-slim AS node
FROM --platform=$BUILDPLATFORM composer:2.11.3 AS composer

# Puts thematiq, launchpad, OpenRegister, dossiq and pipelinq in place. Each is
# pinned to a release; <APP>_REF builds a commit or branch from source instead
# (the Image workflow's pins, to measure a branch). What it makes is the same
# on every CPU, so it runs once, on the platform of the builder.
FROM --platform=$BUILDPLATFORM nextcloud:${NEXTCLOUD_VERSION} AS build

ARG THEMATIQ_VERSION=1.2.55-unstable.20261201071538
ARG LAUNCHPAD_VERSION=1.1.29-unstable.20261130172551
ARG OPENREGISTER_VERSION=2.2.0-dev.20261129002949
ARG DOSSIQ_VERSION=0.4.77-unstable.20261129094808
ARG PIPELINQ_VERSION=0.5.56-unstable.20261130082334
# thematiq and launchpad development, so the pixel guard measures what the KvK
# work merges there (lane ZG). Empty builds the *_VERSION release again.
ARG THEMATIQ_REF=1cbb7391ad7849ec084b3f883453fcd6001263f5
# launchpad development: the announcements in the reader's language and the role
# users on their own pages (launchpad #2924), before launchpad releases them.
ARG LAUNCHPAD_REF=615d69f844cc46381c52bc973f7ac6a10355f8c5
ARG OPENREGISTER_REF=
ARG DOSSIQ_REF=
ARG PIPELINQ_REF=

COPY --from=composer /usr/bin/composer /usr/local/bin/composer
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --chmod=0755 image/build-app.sh /build-app.sh

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends git unzip patch python3 make g++; \
    rm -rf /var/lib/apt/lists/*; \
    ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm; \
    ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx; \
    npm install -g npm@11

ENV COMPOSER_ALLOW_SUPERUSER=1
# One app at a time: webpack builds side by side do not fit a CI runner.
RUN --mount=type=secret,id=github_token /build-app.sh thematiq "${THEMATIQ_REF:-v$THEMATIQ_VERSION}"
RUN --mount=type=secret,id=github_token /build-app.sh launchpad "${LAUNCHPAD_REF:-v$LAUNCHPAD_VERSION}"
RUN --mount=type=secret,id=github_token /build-app.sh openregister "${OPENREGISTER_REF:-v$OPENREGISTER_VERSION}"
RUN --mount=type=secret,id=github_token /build-app.sh dossiq "${DOSSIQ_REF:-v$DOSSIQ_VERSION}"
RUN --mount=type=secret,id=github_token /build-app.sh pipelinq "${PIPELINQ_REF:-v$PIPELINQ_VERSION}"

FROM nextcloud:${NEXTCLOUD_VERSION} AS apps

ARG INTEGRATION_OPENPROJECT_VERSION=3.3.0
ARG OPENCATALOGI_VERSION=2.1.97-unstable.20261130084331
ARG USER_OIDC_VERSION=8.13.0
ARG CALENDAR_VERSION=6.7.0
ARG MAIL_VERSION=5.13.4

RUN set -eux; \
    cd /usr/src/nextcloud/custom_apps; \
    curl -fsSL "https://github.com/nextcloud/integration_openproject/releases/download/v${INTEGRATION_OPENPROJECT_VERSION}/integration_openproject-${INTEGRATION_OPENPROJECT_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/ConductionNL/opencatalogi/releases/download/v${OPENCATALOGI_VERSION}/opencatalogi-${OPENCATALOGI_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud-releases/user_oidc/releases/download/v${USER_OIDC_VERSION}/user_oidc-v${USER_OIDC_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud-releases/calendar/releases/download/v${CALENDAR_VERSION}/calendar-v${CALENDAR_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud-releases/mail/releases/download/v${MAIL_VERSION}/mail-v${MAIL_VERSION}.tar.gz" | tar -xz; \
    test -f opencatalogi/appinfo/info.xml

COPY --from=build /usr/src/nextcloud/custom_apps/thematiq /usr/src/nextcloud/custom_apps/thematiq
COPY --from=build /usr/src/nextcloud/custom_apps/launchpad /usr/src/nextcloud/custom_apps/launchpad
COPY --from=build /usr/src/nextcloud/custom_apps/openregister /usr/src/nextcloud/custom_apps/openregister
COPY --from=build /usr/src/nextcloud/custom_apps/dossiq /usr/src/nextcloud/custom_apps/dossiq
COPY --from=build /usr/src/nextcloud/custom_apps/pipelinq /usr/src/nextcloud/custom_apps/pipelinq
RUN set -eux; \
    cd /usr/src/nextcloud/custom_apps; \
    test -f user_oidc/appinfo/info.xml; \
    test -f calendar/appinfo/info.xml; \
    test -f mail/appinfo/info.xml; \
    test -f openregister/appinfo/info.xml; \
    test -f openregister/lib/Settings/example-sets/zuiddrecht.json; \
    test -f openregister/lib/Settings/brp_register.json; \
    test -f openregister/lib/Settings/kvk_register.json; \
    test -f opencatalogi/lib/Settings/example-sets/zuiddrecht.json; \
    test -f dossiq/lib/Settings/example-sets/zuiddrecht.json; \
    test -f pipelinq/lib/Settings/example-sets/zuiddrecht.json; \
    test -f launchpad/data/demo-seed/zuiddrecht-boards.json; \
    test -f thematiq/css/tokens/zuiddrecht.css; \
    chown -R www-data:www-data /usr/src/nextcloud/custom_apps; \
    chown www-data:www-data /usr/src/nextcloud/config /usr/src/nextcloud/data /usr/src/nextcloud/.htaccess; \
    sed -i 's#/var/www/html#/usr/src/nextcloud#' \
        /etc/apache2/sites-available/000-default.conf /var/spool/cron/crontabs/www-data; \
    sed -i 's#<VirtualHost \*:80>#<VirtualHost *:*>#' /etc/apache2/sites-available/000-default.conf

COPY image/apache.conf /etc/apache2/conf-enabled/zuiddrecht.conf
COPY image/zuiddrecht.config.php /usr/src/nextcloud/config/
COPY --chmod=0755 image/entrypoint.sh /zuiddrecht-entrypoint.sh
COPY image/first-start.php /zuiddrecht-first-start.php

WORKDIR /usr/src/nextcloud
ENTRYPOINT ["/zuiddrecht-entrypoint.sh"]
CMD ["apache2-foreground"]

LABEL org.opencontainers.image.source="https://github.com/ConductionNL/zuiddrecht" \
      org.opencontainers.image.licenses="EUPL-1.2"

# The database with the demo restored into a data directory outside the
# image's volume, so a new container starts on it at once. It holds two
# databases: nextcloud and openproject. Restoring per
# architecture keeps the data directory native to each platform.
FROM postgres:17-alpine AS db

ENV PGDATA=/var/lib/postgresql/seed

COPY snapshot/out/db.sql /tmp/db.sql
RUN set -eux; \
    install -d -o postgres -g postgres -m 0700 "$PGDATA"; \
    gosu postgres initdb --username=nextcloud --auth-local=trust --auth-host=scram-sha-256 >/dev/null; \
    echo 'host all all all scram-sha-256' >> "$PGDATA/pg_hba.conf"; \
    gosu postgres pg_ctl -w -o "-c listen_addresses=''" start; \
    gosu postgres psql -q -v ON_ERROR_STOP=1 -U nextcloud -d postgres -f /tmp/db.sql >/dev/null; \
    gosu postgres pg_ctl -w -m fast stop; \
    rm /tmp/db.sql

LABEL org.opencontainers.image.source="https://github.com/ConductionNL/zuiddrecht" \
      org.opencontainers.image.description="Database of the Zuiddrecht demo environment, with the demo loaded" \
      org.opencontainers.image.licenses="EUPL-1.2"

FROM apps AS nextcloud

COPY --chown=www-data:www-data snapshot/out/config.php /usr/src/nextcloud/config/config.php
COPY --chown=www-data:www-data snapshot/out/data/ /usr/src/nextcloud/data/
COPY --chown=www-data:www-data snapshot/out/.htaccess /usr/src/nextcloud/.htaccess
RUN rm /usr/src/nextcloud/config/CAN_INSTALL

LABEL org.opencontainers.image.description="Nextcloud demo environment of the fictitious municipality Zuiddrecht, with thematiq, launchpad and OpenProject"
