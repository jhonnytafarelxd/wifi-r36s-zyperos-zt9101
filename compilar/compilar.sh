#!/bin/bash
# Compila o driver ZT9101 para o kernel do ZyperOS. Precisa de Docker e de uns
# 3 GB livres. O resultado sai em saida/zt9101_ztopmac_usb.ko.
# No Windows, rode pelo Git Bash.
set -euo pipefail
export MSYS_NO_PATHCONV=1
RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && (pwd -W 2>/dev/null || pwd))
docker build -t wifi-r36s-zyperos-zt9101 "$RAIZ/compilar"
docker run --rm -v "$RAIZ:/repo" -v wifi-r36s-zyperos-zt9101:/w wifi-r36s-zyperos-zt9101 \
	bash /repo/compilar/dentro-do-docker.sh
