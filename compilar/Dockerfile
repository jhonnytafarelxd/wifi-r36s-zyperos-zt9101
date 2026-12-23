FROM ubuntu:26.04
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
    build-essential gcc-aarch64-linux-gnu bc flex bison libssl-dev libelf-dev \
    curl ca-certificates git xz-utils patch python3 cpio kmod rsync shellcheck >/dev/null
