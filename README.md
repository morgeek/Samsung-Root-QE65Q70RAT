# Samsung-Root-QE65Q70RAT

Root USB-boot pour TV Samsung Tizen (QE65Q70RAT, châssis "Samsung Muse Series", ARMv7, Tizen 5.0), build via Nix dans un LXC Proxmox, avec guide d'optimisation/debloat et image prête à l'emploi pour la communauté.

Basé sur [Luminger/samsung-tv-usb-root](https://github.com/Luminger/samsung-tv-usb-root) pour l'exploit de root USB, et sur le guide d'optimisation/debloat publié par [u/Money-Ad-9907](https://www.reddit.com/user/Money-Ad-9907/) sur r/Tizen (["Root guide for TV QE65Q70RAT, FW ver TMSMDEUC15100"](https://www.reddit.com/r/Tizen/comments/1y7dkos/root_guide_for_tv_qe65q70rat_fw_ver_tmsmdeuc15100/)). Ce dépôt documente :
- le processus de build reproductible (Nix, dans un conteneur Proxmox),
- l'optimisation post-root (debloat, 0 W veille),
- la reconnaissance système complète (services, ports, stockage, tuner DVB),
- une image **communautaire prête à flasher**, avec clé SSH jetable.

⚠️ **Expérimental.** Testé sur un seul modèle/firmware. Root via vulnérabilité de boot USB, racine non garantie après mise à jour firmware. Sauvegarde tes réglages avant de commencer. Aucune garantie.

## Contenu

- [`docs/build-guide.md`](docs/build-guide.md) — build de l'image dans un LXC Proxmox (Nix, cache, dimensionnement du conteneur)
- [`docs/optimization-guide.md`](docs/optimization-guide.md) — debloat, 0 W veille, correctif des boucles de crash
- [`docs/recon-findings.md`](docs/recon-findings.md) — ce qu'on trouve sur le système une fois rooté (ports, services, tuner, stockage)
- [`docs/community-image.md`](docs/community-image.md) — modèle de sécurité de l'image communautaire (clé jetable)
- [`docs/ssh-persistence-research.md`](docs/ssh-persistence-research.md) — peut-on rendre le root permanent sans la clé USB ? (recherche en cours, rien d'implémenté)
- [`scripts/debloat.sh`](scripts/debloat.sh) — script de désactivation des paquets (réversible)
- [`scripts/recon.sh`](scripts/recon.sh) — script de reconnaissance système (lecture seule)
- [`CHANGELOG.md`](CHANGELOG.md) — journal des changements

## Les deux images

| Image | Clé autorisée | Usage |
|---|---|---|
| Image **personnelle** | Ta propre clé publique | Pour rooter ta propre TV. Clé privée jamais partagée. |
| Image **communautaire** | Clé "setup" jetable, publiée avec ce dépôt | Pour que n'importe qui puisse rooter sa TV sans rebuild. **À remplacer immédiatement après connexion** (voir `docs/community-image.md`). |

Les deux se construisent avec la même commande, seule la clé `--authorized-keys` change — voir `docs/build-guide.md`.

Les images `.img` elles-mêmes (personnelle et communautaire) ne sont pas versionnées dans ce dépôt (binaires + clé jetable) ; elles sont publiées en **Release GitHub** une fois la clé privée correctement récupérée — voir `community-key/README.md`.

## Licence

Code et documentation de ce dépôt : MIT. Le projet amont (`samsung-tv-usb-root`) a sa propre licence — vérifie-la avant redistribution.
