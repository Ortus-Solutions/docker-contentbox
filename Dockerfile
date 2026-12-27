# ContentBox 7 on the BoxLang MiniServer (the :latest and :7.x tags).
# https://hub.docker.com/r/ortussolutions/boxlang
ARG BASE_IMAGE=ortussolutions/boxlang:miniserver
FROM ${BASE_IMAGE}

LABEL maintainer="Luis Majano <lmajano@ortussolutions.com>"
LABEL repository="https://github.com/Ortus-Solutions/docker-contentbox"

# Build arguments
#   CONTENTBOX_VERSION   the ContentBox release to install, for example 7.0.0 or 7.0.0-snapshot
#   CONTENTBOX_APP_URL  optional: a full url of a contentbox-app zip, used in place of the release download
#   IMAGE_VERSION, TAGS  are written to /app/.image-version for debugging
ARG CONTENTBOX_VERSION=
ARG CONTENTBOX_APP_URL=
ARG IMAGE_VERSION=7.0.0
ARG TAGS=ortussolutions/contentbox:test

LABEL version="${IMAGE_VERSION}"

# Where BoxLang keeps its modules and configuration, the same for the build and for the running container
ENV BOXLANG_HOME=/usr/local/boxlang-home

# ContentBox needs a few more resources than the base image default, and the rewrite file of a ColdBox app
ENV MIN_MEMORY=512m
ENV MAX_MEMORY=1g
ENV REWRITES=true
ENV REWRITE_FILE=index.cfm

COPY resources/ ${BUILD_DIR}/contentbox/resources/
COPY build/*.sh ${BUILD_DIR}/contentbox/
RUN chmod +x ${BUILD_DIR}/contentbox/*.sh \
	&& ${BUILD_DIR}/contentbox/contentbox-setup.sh

# The ContentBox custom content (themes, widgets, modules, media) and the default SQLite database
VOLUME [ "/app/modules_app/contentbox-custom", "/data" ]

# The first start builds the database and takes about a minute
ENV HEALTHCHECK_URI="http://127.0.0.1:${PORT}/"
HEALTHCHECK --interval=30s --timeout=30s --retries=3 --start-period=180s CMD curl --fail --silent --output /dev/null ${HEALTHCHECK_URI} || exit 1

CMD ["/bin/sh", "-c", "${BUILD_DIR}/contentbox/contentbox-run.sh"]
