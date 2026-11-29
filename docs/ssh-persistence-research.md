# SSH/root permanent sans clé USB ? (recherche, rien d'implémenté)

## Question

Peut-on garder un accès SSH root à chaque boot, sans devoir réinsérer la clé USB "service" et refaire un cold boot à chaque fois ?

## Constats (lecture seule, aucune modification du système)

- `/` est monté en **`vdfs` (ro, relatime)** — filesystem propriétaire Samsung, vraiment en lecture seule (pas un overlay avec branche inscriptible accessible simplement).
- `/etc` est read-only (test d'écriture direct refusé : `Read-only file system`).
- Les chemins de recherche systemd incluent `/etc/systemd/system` et `/usr/lib/systemd/system`, mais ces deux chemins sont sur des partitions en lecture seule → impossible d'y déposer une unit persistante par cette voie.
- `/run/systemd/*` (utilisé par les masques "runtime" du guide d'optimisation) est en tmpfs → perdu à chaque reboot, par construction.
- Le script d'amorçage de l'exploit (`stage1.sh`) est trouvé **sur la clé USB elle-même** (`/opt/media/USBDriveA2/stage1.sh`), pas référencé ailleurs dans la config systemd — le point d'injection de la vulnérabilité semble câblé sur la présence physique d'un volume USB spécifique au boot, pas sur un chemin générique redirigeable.
- `/opt` (partition `mmcblk0p21`, ~1.5 Go libres) est **réellement inscriptible** — c'est là que vivent les apps utilisateur installées (`/opt/usr/apps/...`) et la base `pkgmgr`.
- La table `package_app_info` du gestionnaire de paquets a une colonne `app_autorestart` — mécanisme par-app, pas un hook root général, mais suggère que le système a une notion de "redémarrage automatique d'app" qu'on n'a pas encore explorée en détail.

## Piste envisageable (non testée, risque réel)

Technique historique utilisée sur d'anciens modèles rootés (communauté SamyGO, ~2015-2018) : empaqueter un petit widget Tizen légitime (signature appropriée ou sideload via dossier `userwidget`), l'installer dans `/opt` via `pkgcmd`, puis le configurer en **Auto Start** (menu TV : Smart Hub → Paramètres → Auto Start) pour qu'il relance dropbear/réapplique le root à chaque démarrage — sans dépendre de la clé USB.

**Pourquoi ce n'est pas fait ici** :
- Nécessite de packager un véritable binaire/app Tizen (`.wgt` ou natif), avec la bonne structure de manifeste — travail de dev non négligeable.
- Risque de laisser la TV dans un état incohérent si l'app est mal signée/installée (a priori récupérable par reset d'usine, mais pas vérifié).
- Pas testé du tout sur le matériel de ce dépôt.

C'est documenté ici comme **piste de recherche future**, pas comme une procédure à suivre. Contributions bienvenues si quelqu'un explore ça plus loin.

## Conclusion actuelle

Pas de solution simple. Le modèle "clé USB = clé de service, root/SSH actifs seulement quand elle est insérée" reste la méthode recommandée pour l'instant.
