ARG PG_MAJOR=17
ARG VARIANT=alpine
FROM postgres:${PG_MAJOR}-${VARIANT}

# Install build dependencies for PostgreSQL C extensions
RUN set -eux; \
    apk add --no-cache \
        build-base \
        make \
        ca-certificates \
        postgresql${PG_MAJOR}-dev \
        clang19 \
        llvm19

WORKDIR /build
