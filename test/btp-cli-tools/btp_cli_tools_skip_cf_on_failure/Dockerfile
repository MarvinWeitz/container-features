FROM mcr.microsoft.com/devcontainers/base:debian

# Sends every HTTPS download by wget to a closed port, so that neither the apt signing key nor the
# GitHub release can be fetched and this scenario always runs the skip-cf-on-failure fallback.
RUN echo 'https_proxy = http://127.0.0.1:9' > /etc/wgetrc-blocked
ENV WGETRC=/etc/wgetrc-blocked
