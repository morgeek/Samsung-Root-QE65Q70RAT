# Build dans un LXC Proxmox

## Pourquoi un LXC et pas direct sur l'hôte

Isoler le toolchain Nix (lourd, beaucoup de dépendances de compilation croisée) du reste de l'infra Proxmox. Le conteneur est jetable — on peut le garder pour des rebuilds futurs ou le détruire après usage.

## Dimensionnement du conteneur

Le build (binutils → gcc → musl libc → headers noyau Linux → dropbear → assemblage final de l'image) est un **vrai cross-compile C/C++**, gourmand en CPU, RAM et disque.

Config qui fonctionne (testée) :

| Ressource | Valeur minimale conseillée | Note |
|---|---|---|
| Template | Debian 12 (ou dérivé : Ubuntu 24.04 utilisé ici, template Debian absent du storage local) | |
| Cores | 4 | 1 seul cœur = build extrêmement lent |
| Mémoire | 4096 Mo | **Critique** : avec 1024 Mo + 4 cores, le build thrash en swap (quasi 100% swap, CPU réel <10%) au lieu d'accélérer |
| Swap | 2048 Mo | |
| Disque racine | **30 Go minimum** | Le toolchain complet + artefacts intermédiaires dépassent largement 12 Go ; un échec "no space left on device" en plein milieu de `gcc install-headers-tar` est un symptôme classique de sous-dimensionnement |
| Réseau | DHCP, firewall activé | |
| unprivileged | oui, `nesting=1` | |

Tout ça s'ajuste **à chaud** sans redémarrer le conteneur (cores/mémoire/swap via cgroups, disque via resize LVM-thin + `resize2fs` en ligne).

## Setup du conteneur

```bash
apt update && apt install -y curl git xz-utils openssh-client sudo
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""
sh <(curl -L https://nixos.org/nix/install) --daemon
. /etc/profile.d/nix.sh && nix --version
echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf
sudo systemctl restart nix-daemon
git clone https://github.com/Luminger/samsung-tv-usb-root.git
cd samsung-tv-usb-root
```

## Build

```bash
nix run . -- --exploit-profile tv --authorized-keys ~/.ssh/id_ed25519.pub --out out/tv-usb-root.img --force
```

Pour une **seconde image** (ex. communautaire avec une autre clé), **pas besoin de relancer tout le build** : Nix réutilise le store déjà peuplé. Seule la clé change :

```bash
ssh-keygen -t ed25519 -f ~/community-key/tv-root-setup -N "" -C "samsung-tv-usb-root-community-setup-key"
nix run . -- --exploit-profile tv --authorized-keys ~/community-key/tv-root-setup.pub --out out/tv-usb-root-community.img --force
```

Le second run a reconstruit seulement 9 des 35 dérivations initiales et s'est terminé quasi instantanément (cache Nix).

## Vérifier l'intégrité

```bash
sha256sum out/*.img
```
Le build imprime aussi le sha256 à la fin et un résumé des clés utilisées (`authorized_keys`, beacon, port dropbear, offset du patch UEP).

## Transfert CT → hôte Proxmox → poste de travail

```bash
# Depuis le conteneur
scp out/tv-usb-root.img root@<IP-hote-proxmox>:/tmp/

# Depuis le poste de travail (Mac/Linux)
scp root@<IP-hote-proxmox>:/tmp/tv-usb-root.img ~/Downloads/
shasum -a 256 ~/Downloads/tv-usb-root.img   # comparer au hash annoncé
```

## Flash USB (macOS)

```bash
diskutil list                                  # identifier le bon disque, ex /dev/disk5
diskutil unmountDisk /dev/disk5
sudo dd if=tv-usb-root.img of=/dev/rdisk5 bs=4m   # /dev/rdiskN (raw), pas /dev/diskN
diskutil eject /dev/disk5
```

⚠️ Piège zsh : `if=~/Downloads/x.img` ne développe **pas** le `~` après un `=` par défaut (contrairement à bash). Utilise un chemin relatif (`cd` dans le dossier d'abord) ou `if="$HOME/Downloads/x.img"`.
