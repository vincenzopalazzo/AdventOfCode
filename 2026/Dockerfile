FROM --platform=linux/arm64 debian:sid

ENV DEBIAN_FRONTEND=noninteractive

# GNU Algol 68 front end from GCC 16. The driver is `ga68`.
# Debian unstable packages it (ga68 / ga68-16). Homebrew's gcc formula
# does not pass --enable-languages=algol68, and the runtime is a Linux ELF.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ga68 \
      ca-certificates \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /work
CMD ["ga68", "--version"]
