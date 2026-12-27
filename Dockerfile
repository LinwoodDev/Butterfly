FROM rust:1.100.1 AS onenote-tools

RUN rustup target add wasm32-unknown-unknown \
    && cargo install wasm-pack --version 0.15.0 --locked

# Install Operating system and dependencies
FROM ubuntu:26.04 AS builder

ARG BUILD_FLAVOR=production

RUN apt-get update 
RUN apt-get install -y curl git wget unzip gdb libstdc++6 libglu1-mesa fonts-droid-fallback python3 yq build-essential
RUN apt-get clean

COPY --from=onenote-tools /usr/local/cargo/bin /usr/local/cargo/bin
COPY --from=onenote-tools /usr/local/rustup /usr/local/rustup
ENV RUSTUP_HOME=/usr/local/rustup PATH="/usr/local/cargo/bin:${PATH}"

RUN mkdir /flutter_app/
COPY . /flutter_app
WORKDIR /flutter_app/app

# download Flutter SDK from Flutter Github repo
RUN git clone https://github.com/flutter/flutter.git -b $(yq '.environment.flutter' /flutter_app/app/pubspec.yaml -r) /usr/local/flutter

# Set flutter environment path
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Run flutter doctor
RUN flutter doctor

RUN flutter config --enable-web

# Copy files to container and build. The preview image is also published from
# this Dockerfile, so keep its manifest/icons and Dart branding in sync.
RUN if [ "$BUILD_FLAVOR" = "nightly" ] || [ "$BUILD_FLAVOR" = "development" ] || [ "$BUILD_FLAVOR" = "dev" ]; then cp -rf web_nightly/. web/; fi
# Resolve helper and app Git dependencies in the same layer so Git's local
# clones do not hardlink cached objects from a lower OverlayFS layer.
RUN dart pub get -C ../tools --enforce-lockfile \
    && flutter pub get \
    && dart ../tools/build_onenote_web.dart \
    && dart ../tools/build_onnx_web.dart \
    && flutter build web --no-pub --wasm --no-deprecated-js-interop --release --no-web-resources-cdn --dart-define=flavor="$BUILD_FLAVOR" \
    && dart ../tools/build_web_service_worker.dart

# Nginx Container
FROM nginx:1-alpine

EXPOSE 80

COPY tools/docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /flutter_app/app/build/web /usr/share/nginx/html
