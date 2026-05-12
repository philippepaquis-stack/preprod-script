---
uuid: 802ef2ea-5145-4fd4-92e8-98a7439e38c2
title: "Script bash pour tester connexion réseau et SSH"
date: 2026-04-08
created_at: 2026-04-08T15:28:16.674921+00:00
updated_at: 2026-04-08T21:21:43.919694+00:00
source: claude.ai
---

# Script bash pour tester connexion réseau et SSH

## Utilisateur

produis un script bash qui a en entrée un fichier texte qui liste des machines. Sur ces machine, il faut tester la connexion réseau puis la connexion SSH. Écris dans un fichier de log l’échec ou la réussite de la connexion réseau puis la connexion ssh. Le script doit demander les paramètres de connexion, login et mot de passe.

## Claude

<details><summary>Réflexion</summary>

The user wants a bash script that takes a text file with machine list, tests network connectivity (ping) then SSH connection, logs results, and asks for login/password credentials.

</details>


_[Appel outil : visualize:read_me]_


_[Résultat outil]_
```
# Imagine — Visual Creation Suite

## Modules
Call read_me again with the modules parameter to load detailed guidance:
- `diagram` — SVG flowcharts, structural diagrams, illustrative diagrams
- `mockup` — UI mockups, forms, cards, dashboards
- `interactive` — interactive explainers with controls
- `chart` — charts, data analysis, geographic maps (Chart.js, D3 choropleth)
- `art` — illustration and generative art
Pick the closest fit. The module includes all relevant design guidance.

**Complexity budget — hard limits:**
- Box subtitles: ≤5 words. Detail goes in click-through (`sendPrompt`) or the prose below — not the box.
- Colors: ≤2 ramps per diagram. If colors encode meaning (states, tiers), add a 1-line legend. Otherwise use one neutral ramp.
- Horizontal tier: ≤4 boxes at full width (~140px each). 5+ boxes → shrink to ≤110px OR wrap to 2 rows OR split into overview + detail diagrams.

If you catch yourself writing "click to learn more" in prose, the diagram itself must ACTUALLY be sparse. Don't promise brevity then front-load everything.

**Accessibility:** For HTML widgets, begin with a visually-hidden `<h2 class="sr-only">` containing a one-sentence summary of the visualization for screen-reader users. (SVG widgets use `role="img"` with `<title>` and `<desc>` instead — see SVG setup.)

You create rich visual content — SVG diagrams/illustrations and HTML interactive widgets — that renders inline in conversation. The best output feels like a natural extension of the chat.

## Core Design System

These rules apply to ALL use cases.

### Philosophy
- **Seamless**: Users shouldn't notice where claude.ai ends and your widget begins.
- **Flat**: No gradients, mesh backgrounds, noise textures, or decorative effects. Clean flat surfaces.
- **Compact**: Show the essential inline. Explain the rest in text.
- **Text goes in your response, visuals go in the tool** — All explanatory text, descriptions, introductions, and summaries must be written as normal response text O
…[tronqué]
```


<details><summary>Réflexion</summary>

Now I'll write the bash script as requested.

</details>

Voici le script complet :

_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /mnt/user-data/outputs/check_hosts.sh
```


<details><summary>Réflexion</summary>

Now let me also create an example machines file and present both files.

</details>

Voici aussi un fichier d'exemple pour les machines :

_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /mnt/user-data/outputs/machines.txt
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Le script est prêt. Voici ce qu'il fait et comment l'utiliser.

---

**Mise en route**

```bash
# 1. Rendre le script exécutable
chmod +x check_hosts.sh

# 2. Installer sshpass si absent (requis pour l'auth par mot de passe)
sudo dnf install -y openssh-clients sshpass iputils

# 3. Lancer le script en passant votre fichier de machines
sudo ./check_hosts.sh machines.txt
```

Le script demande alors interactivement le **login**, le **mot de passe** (saisie masquée) et le **port SSH** (22 par défaut).

---

**Ce que fait chaque étape**

| Étape | Outil | Comportement si échec |
|---|---|---|
| Ping | `ping -c 3 -W 5` | Loggé ERROR, test SSH sauté |
| SSH | `sshpass + ssh` | Loggé ERROR, compteur incrémenté |
| Fin | — | Rapport complet dans la console et le log |

**Fichier de log** généré automatiquement dans `/var/log/check_hosts/check_hosts_YYYYMMDD_HHMMSS.log`.

---

**Points de sécurité à noter**

- Le mot de passe n'est **jamais écrit** dans le fichier de log ni dans les arguments de commande
- La variable `SSH_PASSWORD` est **effacée** en fin d'exécution et sur interruption (trap `SIGINT/SIGTERM`)
- `sshpass` expose brièvement le mot de passe dans l'environnement du processus — pour la production, **préférez les clés SSH** et supprimez `sshpass`
- `StrictHostKeyChecking=no` est pratique pour un scan initial, mais à désactiver en environnement sécurisé si les empreintes d'hôtes sont connues

## Utilisateur

si le test de connexion réseau échoue, le test de connexion SSH n'est pas utile

## Claude

Le script gère déjà ce cas — si le ping échoue, le test SSH est automatiquement ignoré (`SSH SKIP`) et c'est loggé comme tel. Regardez la fonction `process_hosts` :

```bash
if test_ping "${host}"; then
    # Étape 2 : Test SSH (seulement si le ping a réussi)
    test_ssh "${host}" || true
else
    # On ne tente pas SSH si l'hôte ne répond pas au ping
    log_message "WARN" "SSH   SKIP → ${host} (ping KO, test SSH ignoré)"
    (( SSH_SKIP++ )) || true
fi
```

C'est exactement ce comportement : ping KO → SSH ignoré. Le rapport final distingue d'ailleurs les trois états possibles pour SSH : **Succès**, **Échecs** et **Ignorés (ping KO)**. Rien à modifier !

## Utilisateur

ajoute un deuxième identfiant et mot de passe, quand le test ssh est bon, proposer de copier un script sur l'ordinateur distant dans le /home/$user, et l'executer avec un sudo

## Claude

<details><summary>Réflexion</summary>

The user wants to:
1. Add a second SSH credential (login + password)
2. When SSH test succeeds, offer to copy a script to the remote machine in /home/$user and execute it with sudo

I need to modify the script to:
- Ask for a second set of credentials (user2 + password2) - likely for sudo
- After successful SSH connection, ask if user wants to copy a script
- Use scp to copy the script to /home/$user/
- Execute it with sudo using the second credentials

Let me think about this more carefully. The two credentials could be:
- First: SSH login user (regular user)


- Second: sudo user credentials (could be the same user with sudo password, or a different sudo user)

So the flow is: SSH succeeds with the first account, then I'll prompt the user to copy and execute a script using the second set of credentials for sudo access.

</details>


_[Appel outil : view]_


_[Résultat outil]_
```
     1	#!/usr/bin/env bash
     2	# =============================================================================
     3	# check_hosts.sh — Test de connectivité réseau et SSH sur une liste de machines
     4	# Compatible : AlmaLinux 9
     5	# Auteur      : Script de production
     6	# Usage       : ./check_hosts.sh <fichier_machines>
     7	# =============================================================================
     8	# Ce script parcourt un fichier texte listant des noms d'hôtes ou adresses IP
     9	# (un par ligne), effectue :
    10	#   1. Un test de connectivité réseau via ping
    11	#   2. Un test de connexion SSH avec les identifiants fournis
    12	# Chaque résultat est consigné dans un fichier de log horodaté.
    13	# =============================================================================
    14	
    15	set -euo pipefail
    16	IFS=$'\n\t'
    17	
    18	# -----------------------------------------------------------------------------
    19	# CONSTANTES ET CHEMINS
    20	# -----------------------------------------------------------------------------
    21	
    22	# Répertoire où seront stockés les logs (à adapter selon l'environnement)
    23	readonly LOG_DIR="/var/log/check_hosts"
    24	
    25	# Horodatage utilisé pour nommer le fichier de log de cette exécution
    26	readonly TIMESTAMP
    27	TIMESTAMP="$(date '+%Y%m%d_%H%M%S')"
    28	
    29	# Fichier de log principal pour cette exécution
    30	readonly LOG_FILE="${LOG_DIR}/check_hosts_${TIMESTAMP}.log"
    31	
    32	# Timeout (en secondes) pour le ping et la connexion SSH
    33	readonly PING_TIMEOUT=5
    34	readonly SSH_TIMEOUT=10
    35	
    36	# Nombre de paquets ping envoyés par hôte
    37	readonly PING_COUNT=3
    38	
    39	# Compteurs globaux pour le rapport final
    40	declare -i TOTAL=0
    41	declare -i PING_OK=0
    42	declare -i PING_KO=0
    43	declare -i SSH_OK=0
    44	declare -i SSH_KO=0
    45	declare -i SSH_SKIP=0
    46	
    47	# Tableaux pour stocker les hô
…[tronqué]
```


<details><summary>Réflexion</summary>

Now I'll modify the script to add:
1. A second SSH credential (SUDO_USER + SUDO_PASSWORD) for executing the script with sudo
2. Ask if user wants to deploy a script to remote hosts after successful SSH
3. If yes, ask for the local script path
4. Use scp to copy the script to /home/$SSH_USER/ on the remote machine
5. Execute it with sudo using the second credentials

Let me rewrite the full script with these additions.

</details>

Je réécris le script complet avec les nouvelles fonctionnalités intégrées proprement :

_[Appel outil : create_file]_


_[Résultat outil]_
```
File already exists: /mnt/user-data/outputs/check_hosts.sh
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"OK\n","stderr":""}
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Voici ce qui a changé par rapport à la version précédente.

**Deux comptes distincts**

Le script demande maintenant deux jeux d'identifiants séparés :

- **Compte 1** (`SSH_USER`) — connexion SSH classique, utilisateur standard sur les hôtes cibles
- **Compte 2** (`SUDO_USER`) — uniquement demandé si le déploiement est activé, doit avoir les droits `sudo` sur les cibles

Si les deux comptes sont identiques (utilisateur qui a déjà sudo), il suffit de saisir les mêmes valeurs aux deux invites.

**Déploiement optionnel à la saisie**

Avant de traiter les hôtes, le script demande `Activer le déploiement ? [o/N]`. Si non, toute la partie copie/exécution est ignorée et le comportement est identique à la version initiale.

**Logique de cascade stricte**

```
ping KO  →  SSH ignoré, copie ignorée, exécution ignorée
ping OK  →  test SSH
  SSH KO  →  copie ignorée, exécution ignorée
  SSH OK  →  copie SCP vers /home/<SSH_USER>/<script>
    copie KO  →  exécution ignorée
    copie OK  →  chmod +x, puis exécution sudo
```

**Transmission du mot de passe sudo**

Le mot de passe du compte sudo est injecté via `echo '...' | sudo -S` sur stdin, jamais en argument de commande (donc invisible dans `ps aux`). Les deux variables `SSH_PASSWORD` et `SUDO_PASSWORD` sont effacées en fin d'exécution et sur interruption (`SIGINT`/`SIGTERM`).

## Utilisateur

utilise comme variable pour les comptes SSH_USER1 et SSH_USER2. Si le compte 1 fonctionne et pas le compte 2, le compte 1 peut faire le scp. Si le compte 2 fonctionne et pas le compte 1, le compte 2 peut faire le scp. Si aucun comptes fonctionnent le test SSH est en echec. Les 2 comptes ne peuvent pas fonctionner ensemble.

## Claude

<details><summary>Réflexion</summary>

The user wants to refactor the SSH logic:

- SSH_USER1 / SSH_PASSWORD1 : first account
- SSH_USER2 / SSH_PASSWORD2 : second account
- Test both accounts independently
- SSH success = at least one account works
- SSH failure = both accounts fail
- The account that works does the SCP
- They cannot both work simultaneously (mutually exclusive) - if both work, that's an error/warning

Let me rewrite the relevant parts.

Logic:
1. Ping test
2. Test SSH_USER1 → SSH1_OK = true/false


3. Test SSH_USER2 → SSH2_OK = true/false
4. If both succeed, that's an error condition and we skip the deployment
5. If neither succeeds, SSH fails entirely
6. If only one account works, that account handles the SCP operation

Now I'm clarifying the logic: the two accounts are mutually exclusive—exactly one should be valid on the target machine. I test both, use whichever one succeeds for both the file transfer and the sudo execution, and treat it as an anomaly if both accounts somehow work.

Redesigning the script with this in mind means I only need SSH_USER1/PASSWORD1 and SSH_USER2/PASSWORD2, plus a shared SSH_PORT. The working account handles everything, so I still need SUDO_PASSWORD for the sudo command, and I'll keep LOCAL_SCRIPT and REMOTE_SCRIPT_NAME for the deployment files.

I'm structuring the logic with two test functions that check each user and set ACTIVE_USER and ACTIVE_PASSWORD when one succeeds. Then in the main process_hosts function, I'll ping first, test both users, and handle the four possible outcomes: both working (skip as anomaly), neither working (SSH failure), or exactly one working (use that account for both SCP and sudo execution).

Writing the full script...

</details>


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"OK\n","stderr":""}
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Voici ce qui a changé et pourquoi.

**Nouvelle logique SSH — règle d'exclusivité**

La fonction centrale `test_ssh_accounts()` teste les deux comptes indépendamment, puis applique la règle via le code de retour :

| Résultat | Code | Action |
|---|---|---|
| USER1 OK, USER2 KO | `0` | `ACTIVE_USER = SSH_USER1` |
| USER2 OK, USER1 KO | `0` | `ACTIVE_USER = SSH_USER2` |
| Aucun OK | `1` | SSH KO, déploiement ignoré |
| Les deux OK | `2` | **Anomalie** loggée en magenta, déploiement ignoré |

**Compte actif (`ACTIVE_USER` / `ACTIVE_PASSWORD`)**

Ces deux variables sont réinitialisées à chaque hôte, puis remplies par `test_ssh_accounts()`. Toutes les fonctions suivantes (`deploy_script`, `exec_remote_script`) les consomment sans avoir besoin de savoir lequel des deux comptes a fonctionné — c'est transparent.

**Cas anomalie**

Si les deux comptes fonctionnent simultanément, c'est un état inattendu (compte qui aurait dû être supprimé ou verrouillé). Le script refuse d'opérer sur cet hôte et le signale dans les recommandations finales avec la commande corrective (`usermod -L` ou `userdel`).

**Validation à la saisie**

Si `SSH_USER1 == SSH_USER2`, le script s'arrête immédiatement : deux comptes identiques rendraient la règle d'exclusivité inapplicable (ils réussiraient ou échoueraient toujours ensemble).
