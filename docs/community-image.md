# Image communautaire — modèle de sécurité

## Objectif

Permettre à quelqu'un de rooter sa propre TV **sans installer Nix ni rebuild quoi que ce soit** : flasher une image toute faite, et ensuite reprendre le contrôle avec sa propre clé.

## Choix retenu : clé "setup" jetable, documentée

- L'image communautaire embarque une clé publique **générée spécifiquement pour ce rôle** (pas une clé personnelle de qui que ce soit).
- La **clé privée correspondante est publiée** avec ce dépôt (fichier `community-key/tv-root-setup`) — c'est voulu : n'importe qui peut flasher l'image et se connecter immédiatement.
- C'est le même modèle que des projets comparables (ex. RootMyTV/webOS-RootmyTV avec mot de passe par défaut documenté) : la sécurité ne repose pas sur le secret de cette clé, mais sur le fait qu'elle est remplacée tout de suite après la première connexion.

## Fenêtre de risque — à dire clairement aux utilisateurs

Entre le moment où l'image est flashée/bootée et le moment où l'utilisateur remplace la clé, **n'importe qui connaissant ce dépôt peut se connecter en root à la TV si elle est exposée sur un réseau non fiable**. Recommandations à donner :
- Faire l'opération sur un réseau local de confiance (pas de Wi-Fi public, pas de port forwarding).
- Remplacer la clé **immédiatement** après la première connexion (procédure ci-dessous).
- Éviter de laisser la TV root avec la clé par défaut connectée à Internet plus que le temps nécessaire.

## Procédure utilisateur (à mettre dans le README du dépôt / release)

1. Flasher `tv-usb-root-community.img` sur une clé USB (voir `build-guide.md`, section flash).
2. Brancher la clé sur la TV, démarrer en forçant le boot USB (voir doc du projet amont pour la combinaison exacte selon le modèle).
3. Se connecter avec la clé privée **publiée dans ce dépôt** (`community-key/tv-root-setup`) :
   ```bash
   chmod 600 community-key/tv-root-setup
   ssh -i community-key/tv-root-setup root@<IP-de-la-TV>
   ```
4. **Remplacer immédiatement** la clé autorisée par la sienne :
   ```bash
   mkdir -p ~/.ssh && ssh-keygen -t ed25519 -f ~/.ssh/ma_tv -N ""
   # sur la TV (toujours connecté avec la clé setup) :
   echo "<contenu de ma_tv.pub>" > /root/.ssh/authorized_keys
   ```
5. Se déconnecter, se reconnecter avec sa propre clé pour confirmer, puis ne plus jamais utiliser la clé "setup" sur cette TV.

## Ce que ce dépôt NE fait PAS

- Pas de mot de passe par défaut (clé uniquement — `PasswordAuthentication no` côté dropbear).
- Pas de persistance au-delà de ce que `samsung-tv-usb-root` fait déjà (root perdu au reboot sans la clé USB réinsérée — voir `ssh-persistence-research.md`).

## Build de cette image

```bash
nix run . -- --exploit-profile tv --authorized-keys community-key/tv-root-setup.pub --out out/tv-usb-root-community.img --force
```
Checksum à publier avec chaque release (voir `CHANGELOG.md`).
