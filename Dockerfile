ARG ALPINE_VERSION
FROM alpine:${ALPINE_VERSION}

ARG INCUS_VERSION
ARG EUDEV_VERSION
ARG DBUS_VERSION
ARG ATTR_VERSION
ARG SQUASHFS_VERSION
ARG XZ_VERSION
ARG ARCH_CFLAGS
ARG GOOS
ARG GOARCH
ARG GOARM64

ENV INCUS_VERSION=${INCUS_VERSION} \
    EUDEV_VERSION=${EUDEV_VERSION} \
    DBUS_VERSION=${DBUS_VERSION} \
    ATTR_VERSION=${ATTR_VERSION} \
    SQUASHFS_VERSION=${SQUASHFS_VERSION} \
    XZ_VERSION=${XZ_VERSION} \
    ARCH_CFLAGS=${ARCH_CFLAGS} \
    GOOS=${GOOS} \
    GOARCH=${GOARCH} \
    GOARM64=${GOARM64} \
    OUT_DIR=/output

COPY scripts/ /scripts/
RUN chmod +x /scripts/*.sh

RUN /scripts/install-deps.sh
RUN /scripts/build-eudev.sh
RUN /scripts/build-dbus.sh

RUN mkdir -p /usr/local/include

WORKDIR /build
RUN /scripts/build-incus.sh
RUN /scripts/build-attr.sh
RUN /scripts/build-squashfs.sh
RUN /scripts/build-xz.sh

RUN /scripts/verify-static.sh