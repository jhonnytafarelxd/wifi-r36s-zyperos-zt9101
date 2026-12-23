#!/bin/bash
# Liga o adaptador Wi-Fi USB ZTop ZT9101 (350b:9101) no R36S com ZyperOS.
# Fica em Roms/Ports e e aberto pela prateleira Ports, uma vez a cada vez que
# o console liga. Nao altera o sistema: carrega o driver que esta na pasta
# wifi-ztop, ao lado deste arquivo. A ultima linha escrita aparece na tela.

AQUI=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
GAMEDIR="$AQUI/wifi-ztop"
LOG="$GAMEDIR/resultado.log"
KO="$GAMEDIR/zt9101_ztopmac_usb.ko"
MOD=zt9101_ztopmac_usb
# Para os testes no computador; no console ficam os valores normais
SYS=${ZT_SYS:-/sys}
PROC=${ZT_PROC:-/proc}
CFG=${ZT_CFG:-/run/zt9101-wifi.cfg}
PAUSA=${ZT_PAUSA:-9}
ESPERA=${ZT_ESPERA:-20}

[ "$(stat -c %s "$LOG" 2>/dev/null || echo 0)" -gt 300000 ] && rm -f "$LOG"

log() { echo "$*" >> "$LOG" 2>/dev/null; }
diz() { echo "$*"; log "TELA: $*"; }

fim() {   # fim CODIGO "texto": deixa a mensagem na tela e volta ao menu
	diz "$2"
	log "codigo $1"
	sync
	sleep "$PAUSA"
	exit "$1"
}

registra() {
	{
		echo "-- modulos"; grep -E '^(zt9101|cfg80211|mac80211)' "$PROC/modules"
		echo "-- redes"; ls "$SYS/class/net"
		echo "-- kernel"
		dmesg | grep -iE 'usb 1-|zt9101|\[ZT|wlan|p2p0|cfg80211|Unknown symbol|disagrees|Oops|Unable to handle|Call trace|dwc2' | tail -n 60
	} >> "$LOG" 2>&1
}

adaptador() {
	local d
	for d in "$SYS"/bus/usb/devices/*; do
		[ "$(cat "$d/idVendor" 2>/dev/null)" = 350b ] || continue
		cat "$d/idProduct" 2>/dev/null
		return 0
	done
	return 1
}

carregado() { grep -q "^$MOD " "$PROC/modules"; }
placa() { [ -d "$SYS/class/net/wlan0" ]; }

PRONTO="WiFi LIGADO! Va em MENU > Connections > Wi-Fi"

log ""
log "########## $(date '+%Y-%m-%d %H:%M:%S')"
log "$(cat "$PROC/version")"
diz "Preparando o WiFi ZTop..."

if placa; then
	registra
	fim 0 "$PRONTO"
fi

# O driver so serve no kernel para o qual foi compilado. Este kernel nao
# confere isso sozinho (sem MODVERSIONS), e carregar no errado pode travar.
if ! cmp -s <(cat "$PROC/version") "$GAMEDIR/kernel.txt"; then
	fim 10 "Erro 10: o ZyperOS mudou, o driver precisa ser refeito"
fi

if ! (cd "$GAMEDIR" && sha256sum -c SHA256SUMS) >> "$LOG" 2>&1; then
	fim 11 "Erro 11: arquivo com defeito, copie a pasta de novo"
fi

if ! ID=$(adaptador); then
	registra
	fim 12 "Erro 12: ligue o adaptador na porta OTG e abra de novo"
fi
log "adaptador 350b:$ID"

if carregado; then
	registra
	fim 13 "Erro 13: tire e ponha o adaptador, ou reinicie"
fi

# Busca com menos transmissoes, 20 MHz e potencia baixa: no R36S este
# adaptador caia da porta ao transmitir com os valores de fabrica.
cat > "$CFG" <<EOF
fw=$GAMEDIR/fw20.bin
fw1=$GAMEDIR/fw30.bin
ifname=wlan0
if2name=p2p0

channelplan=12
work_mode=sta
ssid=ZT9101
channel=1
bw=20M
ba_func_tx=1
ba_func_rx=1
scan_ch_to=110
scan_prb_times=1
scan_que_deep=64
scan_que_node_ttl=10
ars_policy=0
max_ampdu_len_ulimit=3
wlan_guard=1
rf_power1=0
rf_power2=0
vco_cur=31
sdio_clk_pwr_save=0
EOF

diz "Carregando o driver..."
sync
modprobe cfg80211 >> "$LOG" 2>&1 || log "modprobe cfg80211 falhou"
if ! insmod "$KO" cfg="$CFG" >> "$LOG" 2>&1; then
	registra
	fim 14 "Erro 14: o driver nao carregou"
fi

diz "Driver carregado, ligando o adaptador..."
i=0
while [ "$i" -lt "$ESPERA" ] && ! placa; do
	sleep 1
	i=$((i + 1))
done
sleep 1
registra
if placa; then
	fim 0 "$PRONTO"
fi
adaptador > /dev/null || fim 15 "Erro 15: o adaptador desligou, carregue a bateria"
fim 16 "Erro 16: o driver carregou, mas o WiFi nao apareceu"
