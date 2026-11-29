# Changelog

## 2026-11-29

- Build initial de l'image personnelle (`tv-usb-root.img`) dans Proxmox CT 110 (tv-root-build), via Nix.
  - Incident : échec "no space left on device" (disque CT 12G → 30G, résolu en ligne).
  - Incident : build lent par thrashing swap (RAM CT 1024 Mo → 4096 Mo, résolu en ligne).
  - sha256: `1997b61ed94745d80d18188ae068fcfd1ef1723febd5abf50f72f8f46ffc4da0`
- TV rootée avec succès, SSH confirmé fonctionnel.
- Recon système complète effectuée (lecture seule) — voir `docs/recon-findings.md`.
  - Constat : debloat (31 paquets) déjà appliqué et persistant après reboot.
  - Constat : 2 services en boucle de crash (`vdsystem-update-manager` + service info-contenu) non résolus par le debloat seul.
- Recherche sur la persistance SSH sans clé USB — conclusion : pas de solution simple, `/` et `/etc` en lecture seule (vdfs). Piste documentée pour plus tard (`docs/ssh-persistence-research.md`).
- Build de l'image communautaire (`tv-usb-root-community.img`) avec clé jetable, via cache Nix (quasi instantané).
  - sha256: `4e74c3d506534c9f60634b30c425e02cfad5a96f18a97a7fb20ee9271ecd1491`
- Création de ce dépôt.
