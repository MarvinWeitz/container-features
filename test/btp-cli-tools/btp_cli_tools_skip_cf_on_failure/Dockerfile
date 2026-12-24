FROM mcr.microsoft.com/devcontainers/base:debian

# Makes the cf8-cli installation fail whether or not the Cloud Foundry repository is healthy,
# so this scenario always runs the skip-cf-on-failure fallback.
RUN printf '%s\n' 'Package: cf8-cli' 'Pin: release *' 'Pin-Priority: -1' > /etc/apt/preferences.d/block-cf8-cli
