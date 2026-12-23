# WiFi no R36S com ZyperOS: driver do adaptador USB ZTop ZT9101 (350b:9101)

**Português · [English](#english)**

Driver e instalador para usar o adaptador Wi-Fi USB **ZTop ZT9101** no console **R36S** com o sistema **ZyperOS 1.1.2**. É só copiar para o cartão: não precisa formatar nem regravar o sistema.

### [⬇ Baixar o ZIP](https://github.com/jhonnytafarelxd/wifi-r36s-zyperos-zt9101/raw/main/WiFi-ZTop-R36S-ZyperOS-1.1.2.zip)

> **Situação:** o driver foi compilado para o kernel exato do ZyperOS 1.1.2 e conferido contra ele, mas **ainda não foi confirmado funcionando em um console**. Se você testar, conte o resultado em [Issues](https://github.com/jhonnytafarelxd/wifi-r36s-zyperos-zt9101/issues).

## O seu adaptador é este?

| | |
|---|---|
| Fabricante e chip | ZTop (ZTopInc) **ZT9101** |
| ID USB (VID:PID) | **350b:9101** |
| Nome no Linux | `802.11n NIC`, fabricante `ZTopInc` |
| Nome no Windows | `USB 802.11N Wireless USB Adapter` |
| Redes | só 2.4 GHz (802.11n) |

Ele é vendido sem marca, como "adaptador WiFi USB 802.11n" ou "WiFi Free 4". A caixa quase nunca diz o chip, então confira o ID:

1. Ligue o adaptador no PC com Windows.
2. Abra o **Gerenciador de Dispositivos** e ache o adaptador.
3. Botão direito > **Propriedades** > **Detalhes** > **IDs de Hardware**.
4. Tem que aparecer `USB\VID_350B&PID_9101`.

**Apareceu outro número?** Este driver não serve. Veja a [lista de adaptadores que o ZyperOS já aceita](https://zyperos.com/blog/zyperos-wifi-adapter) sem instalar nada.

## Funciona no meu console?

| Item | Precisa ser |
|---|---|
| Sistema | **ZyperOS 1.1.2** para R36S (veja em **MENU > About**) |
| Kernel | 7.1.2, compilado em 18/12/2026 |
| Console | R36S. Os outros que usam o mesmo cartão do ZyperOS (R36H, R36S Plus, clones) têm o mesmo kernel, mas não foram testados |

- **Outra versão do ZyperOS:** o programa percebe, mostra "Erro 10" e não carrega nada. É preciso [compilar de novo](#compilar).
- **ArkOS:** use o [wifi-para-r36s](https://github.com/jhonnytafarelxd/wifi-para-r36s), que é o do ArkOS.

## Como instalar

1. [Baixe o ZIP](https://github.com/jhonnytafarelxd/wifi-r36s-zyperos-zt9101/raw/main/WiFi-ZTop-R36S-ZyperOS-1.1.2.zip) e extraia.
2. Desligue o console e coloque o cartão do ZyperOS no PC.
3. Abra a unidade chamada **ZYPEROS** e copie estes dois itens para dentro de `Roms/Ports`:
   - `WiFi ZTop.sh`
   - `wifi-ztop` (a pasta inteira)
4. Ejete o cartão pelo Windows e coloque de volta no console.

Tem que ficar assim:

```
ZYPEROS
└── Roms
    └── Ports
        ├── WiFi ZTop.sh
        └── wifi-ztop
            ├── zt9101_ztopmac_usb.ko
            ├── fw20.bin
            ├── fw30.bin
            ├── kernel.txt
            └── SHA256SUMS
```

## Como usar

1. Com o console **desligado**, ligue o adaptador na porta **OTG** (não na DC). Se ele for USB comum, use um adaptador USB-C para USB que passe dados.
2. Ligue o console e abra **Ports > WiFi ZTop**.
3. Espere aparecer **"WiFi LIGADO!"** na parte de baixo da tela.
4. Vá em **MENU > Connections > Wi-Fi**, ligue o Wi-Fi, escolha a rede e digite a senha.

**Abra o WiFi ZTop de novo cada vez que ligar o console.** A rede e a senha ficam salvas.

**Desligue o console antes de tirar o adaptador.** Há [relato de travamento](https://github.com/yjun123/ZT9101_vendor_linux_driver/issues/7) com este driver ao tirá-lo com o sistema ligado.

## Deu erro?

| Na tela | O que fazer |
|---|---|
| **Erro 10** | A versão do ZyperOS não é a 1.1.2. O driver precisa ser compilado para a sua |
| **Erro 11** | Arquivo com defeito. Apague e copie a pasta `wifi-ztop` de novo |
| **Erro 12** | O console não vê o adaptador. Confira a porta OTG, o adaptador USB-C e o [modelo](#o-seu-adaptador-é-este) |
| **Erro 13** | O driver já está carregado, mas sem Wi-Fi. Reinicie o console |
| **Erro 14** | O driver não carregou. Abra uma issue com o `resultado.log` |
| **Erro 15** | O adaptador desligou, provavelmente por falta de energia. Carregue a bateria ou troque o adaptador USB-C |
| **Erro 16** | O driver carregou, mas o Wi-Fi não apareceu. Abra uma issue com o `resultado.log` |

Os detalhes ficam em `Roms/Ports/wifi-ztop/resultado.log`, no cartão. O arquivo não guarda senhas, mas dê uma olhada antes de publicar.

## Como remover

Apague `WiFi ZTop.sh` e a pasta `wifi-ztop` de `Roms/Ports` e reinicie. O sistema não é alterado.

## Perguntas comuns

**Por que o driver do ArkOS não funciona no ZyperOS?** O ArkOS usa o kernel 4.4.189 e o ZyperOS usa o 7.1.2. Um driver de kernel só carrega na versão para a qual foi compilado.

**Por que a velocidade é limitada?** O programa usa potência baixa e canal de 20 MHz, porque no R36S com ArkOS este adaptador caía da porta USB ao transmitir com os valores normais.

**Dá para o console criar a própria rede (hotspot)?** Não foi testado com este driver.

## Compilar

Precisa de Docker e uns 3 GB livres. No Windows, rode pelo Git Bash:

```sh
bash compilar/compilar.sh
```

O driver sai em `saida/`. O roteiro baixa o kernel 7.1.2 do kernel.org e aplica os patches e a configuração do ZyperOS 1.1.2.

| Pasta | O que tem |
|---|---|
| [`Ports/`](Ports) | O que vai para o cartão (o mesmo do ZIP) |
| [`fonte/`](fonte) | Código do driver, já corrigido, em [`driver/`](fonte/driver), e as mudanças em [`correcoes.patch`](fonte/correcoes.patch) |
| [`compilar/`](compilar) | Roteiro de compilação e teste do script com um console simulado |

Para outra versão do ZyperOS, troque a versão em `dentro-do-docker.sh`, gere o `Module.symvers` novo com `simbolos.py` (a partir do `Image` e dos módulos daquela versão) e atualize `kernel.txt` e `SHA256SUMS`.

## Créditos e licença

- Driver e firmware: ZTop Microelectronics, pelo repositório [yjun123/ZT9101_vendor_linux_driver](https://github.com/yjun123/ZT9101_vendor_linux_driver) (commit `ffcda8d`), que já trazia o suporte ao kernel 7.1.
- As correções de USB vieram do trabalho de [Oflodorporto/r36s-arkos-zt9101-wifi](https://github.com/Oflodorporto/r36s-arkos-zt9101-wifi) para o ArkOS.
- Sistema: [ZyperOS](https://github.com/tarikbc/ZyperOS), de tarikbc.
- Adaptação para o ZyperOS feita com ajuda do Claude Code.

Licença [GPL-2.0](LICENSE), a mesma do driver. Os firmwares `fw20.bin` e `fw30.bin` são da ZTop, como distribuídos no repositório do driver. Projeto independente, sem ligação oficial com o ZyperOS ou a ZTop.

---

## English

**WiFi driver for the ZTop ZT9101 USB adapter (`350b:9101`) on the R36S handheld running ZyperOS 1.1.2 (Linux 7.1.2, aarch64).** No reflashing: copy two items to the SD card.

> **Status:** built for and checked against the exact ZyperOS 1.1.2 kernel, but **not yet confirmed working on a real console**. Please report your result in [Issues](https://github.com/jhonnytafarelxd/wifi-r36s-zyperos-zt9101/issues).

**Is this your adapter?** Its USB ID must be `350b:9101` (`ZTopInc 802.11n NIC`; on Windows, `USB\VID_350B&PID_9101`). It is sold unbranded as an "802.11n USB WiFi adapter" or "WiFi Free 4". For any other ID, see [the adapters ZyperOS already supports](https://zyperos.com/blog/zyperos-wifi-adapter).

**Install**

1. [Download the ZIP](https://github.com/jhonnytafarelxd/wifi-r36s-zyperos-zt9101/raw/main/WiFi-ZTop-R36S-ZyperOS-1.1.2.zip) and extract it.
2. Copy `WiFi ZTop.sh` and the `wifi-ztop` folder to `Roms/Ports` on the card's **ZYPEROS** partition.
3. With the console off, plug the adapter into the **OTG** port, then turn it on.
4. Open **Ports > WiFi ZTop** and wait for "WiFi LIGADO!" (WiFi is on).
5. Go to **MENU > Connections > Wi-Fi**, pick your network and type its password.

Open **WiFi ZTop** again after every boot. Turn the console off before unplugging the adapter. 2.4 GHz only.

"Erro 10" means your ZyperOS version is not 1.1.2, so the module must be rebuilt: `bash compilar/compilar.sh` (needs Docker). Other errors are logged to `Roms/Ports/wifi-ztop/resultado.log`.

On ArkOS, use [wifi-para-r36s](https://github.com/jhonnytafarelxd/wifi-para-r36s) instead.

License: GPL-2.0. Firmware files belong to ZTop.
