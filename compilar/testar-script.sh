#!/bin/bash
# Cenarios do WiFi ZTop.sh com /sys, /proc, insmod e modprobe de mentira
S="${1:-$(dirname "$0")/../Ports/WiFi ZTop.sh}"; shellcheck -S warning "$S" && echo "shellcheck ok"
falhas=0
cen() { # nome esperado(codigo) preparo
  local n=$1 esp=$2 prep=$3 T; T=$(mktemp -d)
  mkdir -p $T/p/wifi-ztop $T/bin $T/sys/class/net $T/sys/bus/usb/devices/1-1 $T/proc
  cp "$S" $T/p/; echo "Linux version 7.1.2 teste" > $T/proc/version; cp $T/proc/version $T/p/wifi-ztop/kernel.txt
  : > $T/proc/modules; echo 350b > $T/sys/bus/usb/devices/1-1/idVendor; echo 9101 > $T/sys/bus/usb/devices/1-1/idProduct
  echo ko > $T/p/wifi-ztop/zt9101_ztopmac_usb.ko; (cd $T/p/wifi-ztop && sha256sum zt9101_ztopmac_usb.ko > SHA256SUMS)
  printf '#!/bin/bash\nexit 0\n' > $T/bin/modprobe; printf '#!/bin/bash\nexit 0\n' > $T/bin/dmesg
  printf '#!/bin/bash\necho "$*" > %s/insmod.args\nmkdir %s/sys/class/net/wlan0\n' $T $T > $T/bin/insmod
  chmod +x $T/bin/*; eval "$prep"
  out=$(cd $T/p && PATH=$T/bin:$PATH ZT_SYS=$T/sys ZT_PROC=$T/proc ZT_CFG=$T/cfg ZT_PAUSA=0 ZT_ESPERA=1 bash "./WiFi ZTop.sh"); rc=$?
  [ $rc = $esp ] && r=ok || { r=FALHOU; falhas=$((falhas+1)); }
  printf '%-7s %-22s rc=%s | %s\n' $r "$n" $rc "$(tail -n1 <<< "$out")"
  [ "$n" = normal ] && { sed "s#$T#T#g" $T/insmod.args; grep -E '^(fw|fw1|bw|rf_power1|scan_ch_to)=' $T/cfg | sed "s#$T#T#"; }
  rm -rf $T
}
cen normal 0 ':'
cen ja-ligado 0 'mkdir $T/sys/class/net/wlan0'
cen kernel-outro 10 'echo "Linux version 7.1.2 outra" > $T/proc/version'
cen arquivo-ruim 11 'echo x >> $T/p/wifi-ztop/zt9101_ztopmac_usb.ko'
cen sem-adaptador 12 'rm -rf $T/sys/bus/usb/devices/1-1'
cen ja-carregado 13 'echo "zt9101_ztopmac_usb 1 0 - Live 0x0" > $T/proc/modules'
cen insmod-falha 14 'printf "#!/bin/bash\necho Unknown symbol; exit 1\n" > $T/bin/insmod'
cen caiu 15 'printf "#!/bin/bash\nrm -rf $T/sys/bus/usb/devices/1-1\n" > $T/bin/insmod'
cen sem-wlan0 16 'printf "#!/bin/bash\nexit 0\n" > $T/bin/insmod'
echo "falhas: $falhas"
