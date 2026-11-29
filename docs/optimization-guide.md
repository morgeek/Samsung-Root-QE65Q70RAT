# Optimisation post-root (Tizen 5.0, ~1.8 Go RAM)

Source : guide "Samsung Smart TV (Tizen 5.0): Performance Optimization, Ad Blocking & 0 W Standby Power Guide" publié par [u/Money-Ad-9907](https://www.reddit.com/user/Money-Ad-9907/) sur r/Tizen — [« Root guide for TV QE65Q70RAT, FW ver TMSMDEUC15100 »](https://www.reddit.com/r/Tizen/comments/1y7dkos/root_guide_for_tv_qe65q70rat_fw_ver_tmsmdeuc15100/). Reproduit ici en version structurée et vérifié en pratique sur une TV réelle de ce dépôt — tous les crédits du travail d'optimisation reviennent à l'auteur original ci-dessus.

## Principe général

`pkgcmd -D --global` désactive un paquet **de façon persistante** (écrit dans `/opt/dbspace/.pkgmgr_parser.db`, survit reboot/perte de courant/retrait de la clé USB). `pkgcmd -A --global` réactive. **Ne jamais utiliser `-u`** (désinstallation définitive) sur un paquet système.

**Vérifié en pratique** : 31 paquets désactivés via cette méthode sont restés désactivés après un reboot complet, clé USB débranchée entre-temps. La persistance fonctionne comme annoncé.

## Étape 1 — Débloat (réversible)

```bash
for app in \
  org.tizen.hbbtv org.tizen.hbbtv-service \
  org.tizen.ambientapp com.samsung.tv.ambient-support com.samsung.tv.ambientfte \
  org.tizen.voice-app org.tizen.voice-app-service org.tizen.voice-client org.tizen.stt-client \
  com.samsung.tv.farfieldvoice com.samsung.tv.bixbycapsuleviewer com.samsung.tv.mybixby \
  com.samsung.tv.voiceassistant-music com.samsung.tv.csa \
  adplatform.ADPlayer com.samsung.tizen.samsung-analytics \
  com.samsung.tv.csft-daemon com.samsung.tv.csft-serviceapp \
  com.samsung.tv.tvplus \
  com.samsung.tv.billing-helper \
  com.samsung.tv.iot-service-home-cctv com.samsung.tv.iot-service-notification com.samsung.tv.iot-service-vhome \
  com.samsung.tv.mde-continuityagent
do
  pkgcmd -D --global -t app -n "$app"
done
pkill -f 'CloudServerAgent|csft-daemon|billing-helper|tvplus|samsung-analytics|ADPlayer|stt-client|mde-continuityagent' 2>/dev/null || true
```

⚠️ **Si tu utilises l'EPG natif (TNT/câble)** : garde `com.samsung.tv.slive-daemon` et `org.tizen.bms-service` actifs, sinon le guide de programme ne se peuple plus.

## Étape 2 — Icônes Smart Hub (recherche/notifications), optionnel

```bash
for app in com.samsung.tv.searchall com.samsung.tv.coba.search com.samsung.tv.coba.notification \
           com.samsung.tv.notification-app com.samsung.tv.notification-serviceapp; do
  pkgcmd -D --global -t app -n "$app"
done
pkill -f 'tv\.csfs|notification-app|notification-serviceapp' 2>/dev/null || true
```
Rollback immédiat si Smart Hub casse :
```bash
for app in com.samsung.tv.searchall com.samsung.tv.coba.search com.samsung.tv.coba.notification \
           com.samsung.tv.notification-app com.samsung.tv.notification-serviceapp; do
  pkgcmd -A --global -t app -n "$app"
done
```

## Étape 3 — adagentd et boucles de crash (avancé, non testé à fond)

Même masqué en systemd, `adagentd` est relancé directement par `com.samsung.tv.csfs` via `launchpad-process-pool`. Le guide propose un bind-mount de `/bin/true` par-dessus `/usr/bin/adagentd`, combiné à des masques systemd **runtime** (perdus au reboot, donc réappliqués via un script sur la clé USB `stage1.sh`).

**Constat sur une TV réelle de ce dépôt (post-debloat étape 1 seule)** : 2 services restent en boucle `activating (auto-restart)` : `vdsystem-update-manager.service` et un service d'information de contenu. **L'étape 1 seule ne les corrige pas** — il faut l'étape 3 (masques systemd) pour les stopper vraiment. Détail du bind-mount : voir le guide source, section 5 (non reproduit ici car plus invasif, à tester avec prudence).

## Veille 0 W vs mode service (clé USB)

| Mode | Ce qui tourne | Conso veille |
|---|---|---|
| **Quotidien (sans clé USB)** | Paquets désactivés (persistant) | **0 W** |
| **Service (clé USB insérée)** | + SSH (dropbear), masques runtime, bind-mount adagentd | ~11 W |

Le SSH **n'est actif que clé insérée** — c'est voulu (voir `docs/ssh-persistence-research.md`).

Réglages TV complémentaires pour le mode quotidien :
- `Paramètres → Support → Mise à jour logicielle → Mise à jour automatique → Off`
- `Paramètres → Général → Réseau → Paramètres expert → Allumage avec mobile → Off`

## Vérification

```bash
systemctl list-units --all --no-legend --plain | grep ' activating '
ps -eo pid,pcpu,rss,comm --sort=-pcpu | head -n 15
free -m
```

## Rollback total

```bash
for app in $(sqlite3 /opt/dbspace/.pkgmgr_parser.db "select app_id from package_app_info where app_disable='true';"); do
  pkgcmd -A --global -t app -n "$app"
done
```
