# Builds one language of the site and serves it with nginx.
# Select the language with the LANGUAGE build arg:
#   docker build --build-arg LANGUAGE=en -t site-en .   # wouter.info
#   docker build --build-arg LANGUAGE=nl -t site-nl .   # woutervanwijk.nl
ARG HUGO_VERSION=0.172.4
ARG DART_SASS_VERSION=2.2.0

FROM --platform=$BUILDPLATFORM alpine:3.21 AS build
ARG HUGO_VERSION
ARG DART_SASS_VERSION
ARG TARGETARCH
ARG LANGUAGE=en
RUN apk add --no-cache curl tar
# Hugo
RUN curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_${HUGO_VERSION}_linux-${TARGETARCH}.tar.gz" \
    | tar xz -C /usr/local/bin hugo
# Dart Sass (musl build for Alpine); Hugo finds the `sass` executable on PATH.
# The LoveIt theme compiles its SCSS with css.Sass, which requires Dart Sass >= 1.63.
RUN case "${TARGETARCH}" in \
      amd64) SASS_ARCH=x64 ;; \
      arm64) SASS_ARCH=arm64 ;; \
      *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
    esac && \
    curl -fsSL "https://github.com/sass/dart-sass/releases/download/${DART_SASS_VERSION}/dart-sass-${DART_SASS_VERSION}-linux-${SASS_ARCH}-musl.tar.gz" \
    | tar xz -C /opt
ENV PATH="/opt/dart-sass:${PATH}"
WORKDIR /src
COPY . .
RUN hugo -e production --config "config/_default/hugo.toml,config/${LANGUAGE}/hugo.toml" -d /public --minify

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /public /usr/share/nginx/html
EXPOSE 80
