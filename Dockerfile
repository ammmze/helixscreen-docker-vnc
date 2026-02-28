FROM alpine:3.20 AS build
RUN apk add --no-cache bash build-base ccache cmake clang python3 nodejs npm pkgconf curl git openssl-dev sdl2 clang-extra-tools libxml2-utils shellcheck bats fmt cairo pango libpng-dev libjpeg librsvg-dev mesa-dev
RUN git clone --branch v0.13.7 --depth 1 https://github.com/prestonbrown/helixscreen.git /src && \
    cd /src && git submodule update --init --recursive --depth 1
RUN cd /src && \
    # Check/install dependencies
    make check-deps && \
    # Build
    make -j

# Runtime image
FROM ghcr.io/linuxserver/baseimage-kasmvnc:alpine320
COPY --from=build /src/build/bin/helix-screen /usr/local/bin/helix-screen
RUN apk add --no-cache mesa-dev
COPY --from=build /src /src
COPY /root /
RUN chown -R abc:abc /src/config
ENV HELIX_DATA_DIR=/src
