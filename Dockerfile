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

FROM nextcloud:${NEXTCLOUD_VERSION} AS apps

ARG THEMATIQ_VERSION=1.2.55-unstable.20261201060601
ARG LAUNCHPAD_VERSION=1.1.29-unstable.20261130172551
ARG INTEGRATION_OPENPROJECT_VERSION=3.3.0
ARG OPENREGISTER_VERSION=2.2.0-dev.20261129002949
ARG OPENCATALOGI_VERSION=2.1.97-unstable.20261130084331
ARG DOSSIQ_VERSION=0.4.77-unstable.20261129094808
ARG PIPELINQ_VERSION=0.5.56-unstable.20261130082334
ARG USER_OIDC_VERSION=8.13.0
ARG CALENDAR_VERSION=6.7.0
ARG MAIL_VERSION=5.13.4

RUN set -eux; \
    cd /usr/src/nextcloud/custom_apps; \
    curl -fsSL "https://github.com/ConductionNL/thematiq/releases/download/v${THEMATIQ_VERSION}/thematiq-${THEMATIQ_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/ConductionNL/launchpad/releases/download/v${LAUNCHPAD_VERSION}/launchpad-${LAUNCHPAD_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud/integration_openproject/releases/download/v${INTEGRATION_OPENPROJECT_VERSION}/integration_openproject-${INTEGRATION_OPENPROJECT_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/ConductionNL/openregister/releases/download/v${OPENREGISTER_VERSION}/openregister-${OPENREGISTER_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/ConductionNL/opencatalogi/releases/download/v${OPENCATALOGI_VERSION}/opencatalogi-${OPENCATALOGI_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/ConductionNL/dossiq/releases/download/v${DOSSIQ_VERSION}/dossiq-${DOSSIQ_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/ConductionNL/pipelinq/releases/download/v${PIPELINQ_VERSION}/pipelinq-${PIPELINQ_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud-releases/user_oidc/releases/download/v${USER_OIDC_VERSION}/user_oidc-v${USER_OIDC_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud-releases/calendar/releases/download/v${CALENDAR_VERSION}/calendar-v${CALENDAR_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud-releases/mail/releases/download/v${MAIL_VERSION}/mail-v${MAIL_VERSION}.tar.gz" | tar -xz; \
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
