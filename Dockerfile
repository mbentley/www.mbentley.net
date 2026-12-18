# syntax=docker/dockerfile:1
# build
FROM mbentley/hugo:latest AS build
LABEL maintainer="Matt Bentley <mbentley@mbentley.net>"

COPY / /data/

RUN hugo --logLevel info &&\
  chown -R 33:33 /data/public &&\
  find . -type f -exec chmod 644 {} \; &&\
  find . -type d -exec chmod 755 {} \;

# final image
FROM mbentley/nginx:latest
LABEL maintainer="Matt Bentley <mbentley@mbentley.net>"

# --link layers don't depend on the layers below them, so the site content stays cached (and the push can skip it)
#   when the nginx base image changes
COPY --link --from=build /data/public /var/www
