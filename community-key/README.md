# Clé "setup" jetable (communautaire)

- `tv-root-setup.pub` — présente dans ce dépôt (clé publique, embarquée dans `tv-usb-root-community.img`).
  Fingerprint : `SHA256:iaqFgQuWwK5vgR05EVKb/bbHx2HDFw4Ohv7sa8v/eYs`

- `tv-root-setup` (clé **privée**) — **non versionnée dans git** (`.gitignore`), publiée uniquement en pièce jointe de la [Release GitHub](../../releases) correspondante, avec l'image `tv-usb-root-community.img`.

## Récupération et vérification effectuées

La clé privée a été rapatriée directement depuis la machine de build (CT Proxmox `tv-root-build`) via un transfert de fichier, sans jamais être retapée depuis une capture d'écran. Vérification faite avant publication :

```
$ ssh-keygen -lf tv-root-setup.pub
256 SHA256:iaqFgQuWwK5vgR05EVKb/bbHx2HDFw4Ohv7sa8v/eYs samsung-tv-usb-root-community-setup-key (ED25519)

$ ssh-keygen -y -f tv-root-setup | ssh-keygen -lf /dev/stdin
256 SHA256:iaqFgQuWwK5vgR05EVKb/bbHx2HDFw4Ohv7sa8v/eYs samsung-tv-usb-root-community-setup-key (ED25519)
```

Les deux empreintes correspondent exactement : la clé privée récupérée est bien celle associée à `tv-root-setup.pub` embarquée dans l'image.

L'image `tv-usb-root-community.img` (76 MiB) a le sha256 `4e74c3d506534c9f60634b30c425e02cfad52b6f18a97a7fb20ee9271ecd1491`, identique à celui calculé au moment du build sur le CT Proxmox.

## ⚠️ Rappel sécurité

Cette clé privée est **publique, volontairement**, pour que n'importe qui puisse rooter sa TV sans rebuild. Quiconque possède l'image ou cette clé a un accès root SSH à toute TV flashée avec cette image, **jusqu'à ce que son propriétaire remplace `authorized_keys`**. Voir `../docs/community-image.md` pour la procédure à suivre immédiatement après le premier flash.
