---
uuid: 6a710d4b-b326-4e89-93ac-8daaa668f69c
title: "Script de synchronisation serveur distant"
date: 2026-03-08
created_at: 2026-03-08T23:35:02.497127+00:00
updated_at: 2026-03-08T23:41:38.508471+00:00
source: claude.ai
---

# Script de synchronisation serveur distant

## Utilisateur

#!/bin/bash
echo modif-mach.sh userlocal userdistant
#################### save fichiers
jour=`date +%s`
################### saisie du mot de passe
userl="$1"
userd="$2"
stty -echo
read -s -p "Password: " pwd
stty echo
stat=$?
#################### ip serveur distant
for item in $(cat liste.txt)
do
	################## si ok copie fichier et redem serveur secondaire
	if [ $stat -eq 0 ];  then
		      sshpass -p $pwd scp /home/$userl/{file,cacert.pem} userd@$item:/home/$user/
		      sshpass -p $pwd ssh $userd@$item 'echo -e '$pwd' | sudo -S cp /home/localadmin/users /rep'
		      sshpass -p $pwd ssh $userd@$item 'echo -e '$pwd' | sudo -S cp /home/localadmin/{users,clients.conf} /etc/ocsinventory'
		      sshpass -p $pwd ssh $userd@$item 'echo -e '$pwd' | sudo -S systemctl restart ocsinventory.service'
		      #clear
	else
		      echo "########################### Erreur #######################"
		      echo erreur
	fi
done

## Claude

<details><summary>Réflexion</summary>

The user wants me to modernize/improve this existing bash script according to their preferences. Let me analyze the original script:

1. It takes a local user and remote user as arguments
2. Reads a password
3. Iterates over a list of servers from liste.txt
4. Uses sshpass to copy files and run remote commands
5. Restarts ocsinventory service

Issues with the original:
- No `set -euo pipefail`
- Password exposed in command line (sshpass -p $pwd)
- Variable bug: `$user` instead of `$userd`
- `stat=$?` after `read` - read always returns 0 unless EOF, this check is useless


- Missing dry-run mode, logging, and input validation
- The timestamp is captured but never used, and terminal echo isn't properly restored on exit
- Should recommend SSH key-based authentication instead of relying on sshpass for security

I need to rewrite this with proper error handling, logging capabilities, a dry-run option, and better security practices.

</details>


_[Appel outil : view]_


_[Résultat outil]_
```
3.9M	/mnt/skills/public
1.1M	/mnt/skills/public/docx
155K	/mnt/skills/public/docx.skill
1.5K	/mnt/skills/public/docx/LICENSE.txt
20K	/mnt/skills/public/docx/SKILL.md
1.1M	/mnt/skills/public/docx/scripts
15K	/mnt/skills/public/frontend-design
6.0K	/mnt/skills/public/frontend-design.skill
10K	/mnt/skills/public/frontend-design/LICENSE.txt
4.5K	/mnt/skills/public/frontend-design/SKILL.md
60K	/mnt/skills/public/pdf
22K	/mnt/skills/public/pdf.skill
12K	/mnt/skills/public/pdf/FORMS.md
1.5K	/mnt/skills/public/pdf/LICENSE.txt
17K	/mnt/skills/public/pdf/REFERENCE.md
8.0K	/mnt/skills/public/pdf/SKILL.md
22K	/mnt/skills/public/pdf/scripts
1.2M	/mnt/skills/public/pptx
160K	/mnt/skills/public/pptx.skill
1.5K	/mnt/skills/public/pptx/LICENSE.txt
9.5K	/mnt/skills/public/pptx/SKILL.md
7.0K	/mnt/skills/public/pptx/editing.md
13K	/mnt/skills/public/pptx/pptxgenjs.md
1.1M	/mnt/skills/public/pptx/scripts
3.0K	/mnt/skills/public/product-self-knowledge
1.5K	/mnt/skills/public/product-self-knowledge.skill
3.0K	/mnt/skills/public/product-self-knowledge/SKILL.md
1.1M	/mnt/skills/public/xlsx
148K	/mnt/skills/public/xlsx.skill
1.5K	/mnt/skills/public/xlsx/LICENSE.txt
12K	/mnt/skills/public/xlsx/SKILL.md
1.1M	/mnt/skills/public/xlsx/scripts

```


<details><summary>Réflexion</summary>

No specific bash skill. Let me write the improved script directly.

Key improvements to make:
1. `set -euo pipefail`
2. Proper argument validation
3. Fix the `$user` bug → `$userd`
4. Password security (avoid exposing in command line - use sshpass -e with SSHPASS env var, or better yet suggest SSH keys)
5. Dry-run mode
6. Logging
7. Pre/post validation
8. Cleanup on exit (trap)
9. Summary report
10. Fix the `stat` logic (read always succeeds unless EOF)
11. stty echo restoration via trap


12. Writing the script...

</details>

Voici une réécriture complète, avec correction des bugs (dont `$user` au lieu de `$userd`), sécurisation du mot de passe, dry-run, logging et rapport final.

_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

---

Voici un résumé des corrections et améliorations apportées :

**Bugs corrigés**
- `$user` → `$userd` (variable inexistante dans l'original)
- `stat=$?` après `read` était inutile (`read` retourne toujours 0 sauf EOF) — remplacé par une vraie vérification du mot de passe vide
- `stty echo` non restauré en cas d'interruption → géré par `trap cleanup EXIT`
- `date +%s` sauvegardé mais jamais utilisé → remplacé par un timestamp ISO

**Sécurité**
- Le mot de passe est transmis via la variable d'env `SSHPASS` exportée, puis lu par `sshpass -e` — il n'apparaît **jamais** dans `ps aux` ni dans les logs
- `set -euo pipefail` + `IFS=$'\n\t'` pour éviter les comportements non contrôlés
- `StrictHostKeyChecking=accept-new` (à durcir à `yes` en prod si les fingerprints sont déjà connus)

**Robustesse**
- Vérification de `sshpass`, de `liste.txt` et des fichiers sources avant toute action
- Vérification post-redémarrage via `systemctl is-active`
- Continuité sur les hôtes suivants même si un hôte échoue (le `if` absorbe le code de retour)
- Gestion des lignes vides et commentaires dans `liste.txt`

**Recommandation à terme** : migrer vers une authentification par clé SSH (`ssh-copy-id`) pour supprimer complètement `sshpass` et le risque lié au mot de passe en mémoire.

## Utilisateur

supprime l'option dry-run

## Claude

<details><summary>Réflexion</summary>

The user wants me to remove the --dry-run option from the script.

</details>


_[Appel outil : view]_


_[Résultat outil]_
```
     1	#!/usr/bin/env bash
     2	# =============================================================================
     3	# modif-mach.sh — Déploiement de fichiers OCS Inventory sur serveurs distants
     4	# =============================================================================
     5	# Usage :
     6	#   ./modif-mach.sh <user_local> <user_distant> [--dry-run]
     7	#
     8	# Description :
     9	#   Pour chaque hôte listé dans liste.txt, ce script :
    10	#     1. Copie les fichiers "file" et "cacert.pem" depuis le home local
    11	#     2. Déploie users et clients.conf dans /etc/ocsinventory via sudo
    12	#     3. Redémarre le service ocsinventory
    13	#
    14	# Pré-requis :
    15	#   - sshpass installé (dnf install sshpass)
    16	#   - liste.txt dans le même répertoire (une IP/hostname par ligne)
    17	#   - L'utilisateur distant doit avoir les droits sudo sur les cibles
    18	#
    19	# Sécurité :
    20	#   - Le mot de passe est lu de façon interactive (pas en argument CLI)
    21	#   - Il est transmis via la variable d'env SSHPASS (jamais en clair dans ps)
    22	#   - Le mot de passe n'apparaît pas dans les logs
    23	#
    24	# Auteur  : <auteur>
    25	# Version : 2.0
    26	# Date    : $(date +%Y-%m-%d)
    27	# =============================================================================
    28	
    29	set -euo pipefail
    30	IFS=$'\n\t'
    31	
    32	# -----------------------------------------------------------------------------
    33	# CONSTANTES & CONFIGURATION
    34	# -----------------------------------------------------------------------------
    35	
    36	readonly SCRIPT_NAME="$(basename "$0")"
    37	readonly SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
    38	readonly TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
    39	readonly LOG_FILE="/var/log/${SCRIPT_NAME%.sh}_${TIMESTAMP}.log"
    40	readonly HOSTS_FILE="${SCRIPT_DIR}/liste.txt"
    41	
    42	# Fichiers à déployer (chemin relatif depuis le home de l'user local)
    43	readon
…[tronqué]
```


<details><summary>Réflexion</summary>

I need to remove all dry-run related code. Let me do targeted str_replace edits.

</details>


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/modif-mach.sh
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Option `--dry-run` entièrement supprimée : variable `DRY_RUN`, `log_dry()`, les blocs conditionnels dans `remote_exec()`, `remote_copy()`, `process_host()` et `process_all_hosts()`, ainsi que les références dans `usage()`, `main()` et l'en-tête. Le reste du script est inchangé.
