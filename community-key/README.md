# Clé "setup" jetable

- `tv-root-setup.pub` — présente dans ce dépôt (clé publique, embarquée dans `tv-usb-root-community.img`).
  Fingerprint : `SHA256:iaqFgQuWwK5vgR05EVKb/bbHx2HDFw4Ohv7sa8v/eYs`

- `tv-root-setup` (clé **privée**) — **volontairement non recopiée ici depuis une capture d'écran** pour éviter toute erreur de transcription sur du matériel cryptographique. À récupérer directement depuis la machine de build et à committer explicitement si tu veux la publier (c'est le modèle voulu pour l'image communautaire, voir `docs/community-image.md`) :

  ```bash
  # Depuis le CT Proxmox (tv-root-build) :
  scp ~/community-key/tv-root-setup root@<IP-hote-proxmox>:/tmp/

  # Depuis ton poste de travail :
  scp root@<IP-hote-proxmox>:/tmp/tv-root-setup community-key/tv-root-setup
  chmod 600 community-key/tv-root-setup

  # Vérifier que la clé privée correspond bien à la publique ci-dessus avant de committer :
  ssh-keygen -y -f community-key/tv-root-setup
  # doit afficher exactement : ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOxYupfBM+8BOub0u7kMT4BFtXXJdbi0v3/Jc7KRzRk
  ssh-keygen -lf community-key/tv-root-setup.pub
  # doit afficher : 256 SHA256:iaqFgQuWwK5vgR05EVKb/bbHx2HDFw4Ohv7sa8v/eYs ...
  ```

L'image `out/tv-usb-root-community.img` (sha256 `4e74c3d506534c9f60634b30c425e02cfad5a96f18a97a7fb20ee9271ecd1491`) est aussi à récupérer depuis le CT (même méthode `scp`, voir `docs/build-guide.md`) et à publier en tant que **Release GitHub** (binaire), pas en commit git direct.
