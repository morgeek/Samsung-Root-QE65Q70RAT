# Reconnaissance système (post-root, lecture seule)

Relevé sur une TV réelle (Samsung Muse Series, ARMv7 rev 0, Tizen 5.0), 15 min après boot, clé USB insérée.

## Matériel

```
Hardware    : Samsung Muse Series (Flattened Device Tree)
model name  : ARMv7 Processor rev 0 (v7l)
```
Confirme la cible de build `armv7l-unknown-linux-musleabi`.

## Mémoire

```
Mem: total 1868  used 1040  free 394  available 758  (Mo)
Swap: total 934  used 273  free 661  (Mo)
```

## Stockage

```
/dev/root (vdfs, ro)        1.6G  1.6G    0   100%  /
/dev/mmcblk0p21             4.1G  2.6G  1.5G   64%  /opt            ← inscriptible, de la marge
/dev/mmcblk0p20              20M  2.7M   18M   14%  /mnt/systemrw   ← inscriptible mais minuscule
/dev/sda2 (clé USB)          64M  512K   64M    1%  /opt/media/USBDriveA2
```
`/` est en lecture seule sur un filesystem propriétaire (`vdfs`), pas un overlay standard. `/etc` est également read-only (confirmé par test d'écriture). Voir `ssh-persistence-research.md` pour les implications.

## Tuner DVB

```
/dev/dvb/adapter0   existe
```
API Linux DVB standard exposée. Piste **non explorée** pour un bridge réseau type "sat>ip"/TVHeadend vers un PVR externe (Dispatcharr, etc.) — nécessiterait un cross-compile supplémentaire pour armv7l/musl. Projet futur, pas de code ici.

## Ports réseau ouverts (extrait, `netstat -tlnp`)

| Port | Process | Rôle probable |
|---|---|---|
| 22 | dropbearmulti | Notre SSH root (vient de l'exploit, pas natif) |
| 8001 / 8002 | msf-server | API WebSocket officielle Tizen (utilisée par l'intégration Home Assistant standard) |
| 9080 | netflix-app | Serveur local de l'appli Netflix (découverte second écran ?) |
| 9197 | dmr | **Digital Media Renderer DLNA** — la TV peut recevoir du cast DLNA nativement |
| 8187 | allshare-svc | Samsung AllShare (DLNA) |
| 7678 | remote-server | Contrôle distant (SmartThings ?) |
| 1515 / 7059 / 9110 | ipcontrol-serv | Contrôle IP — piste pour contrôle HA plus fin que l'API standard |
| 9119 | screen_sharing | Miracast/mirroring |
| 6986 (x5) | airplay-servic | AirPlay natif |
| 8080 / 8443 | webserver | Serveur web local, contenu non inspecté |

Pas de Samba (`smbd`/`testparm` absents), pas de `crontab`.

## Paquets désactivés persistants (après debloat étape 1)

31 paquets confirmés désactivés et **toujours désactivés après reboot** (voir `optimization-guide.md` pour la liste). EPG (`slive-daemon`, `bms-service`) volontairement laissé actif.

## Services en échec

~20 services en `failed` (pas en boucle) : mode hôtel (`ep-hotel-hms-launcher`), AOC enabler (signage), NFC monitor, license-manager-agent, BrowserFramework Tizen natif, vrtinstaller, `ses-usb-installer` (x2), debugger distant (`socite-remote`). Probablement tous sans impact en usage domestique — à confirmer dans le temps.

## Services en boucle de crash (non résolus par le debloat seul)

```
vdsystem-update-manager.service        activating (auto-restart)
<service info-contenu, nom tronqué>    activating (auto-restart)
```
Correctif : voir `optimization-guide.md`, étape 3 (masques systemd + bind-mount, non testé en profondeur).
