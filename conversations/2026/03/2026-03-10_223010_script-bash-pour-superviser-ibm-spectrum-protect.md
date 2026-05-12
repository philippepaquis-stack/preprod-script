---
uuid: 24104046-57be-48a2-83d7-7c2ebf49a621
title: "Script bash pour superviser IBM Spectrum Protect"
date: 2026-03-10
created_at: 2026-03-10T22:30:10.158467+00:00
updated_at: 2026-03-10T23:07:22.118366+00:00
source: claude.ai
---

# Script bash pour superviser IBM Spectrum Protect

## Utilisateur

écris un script bash qui permet d’interroger un serveur IBM Spectrum Protect pour superviser les sauvegardes des serveurs

## Claude

<details><summary>Réflexion</summary>

The user wants a bash script to query an IBM Spectrum Protect (formerly TSM - Tivoli Storage Manager) server to monitor server backups. Let me create a comprehensive script following all the constraints specified.

Key aspects to cover:
- Connect to IBM SP server via `dsmadmc` (administrative command-line client)
- Query backup status of nodes
- Check last backup dates, missed backups, schedules
- Generate a report
- dry-run mode
- AlmaLinux 9 compatible
- All the robustness requirements

IBM Spectrum Protect key commands via dsmadmc:
- `QUERY NODE` - list nodes


- `QUERY FILESPACE` - check filespaces
- `QUERY EVENT` - check scheduled events/backup status
- `QUERY SESSION` - active sessions
- `QUERY OCCUPANCY` - storage occupancy
- `SELECT * FROM SUMMARY` - backup summary
- `QUERY ACTLOG` - activity log

Now I'll write the script...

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

No specific skill for bash scripts. Let me write the script directly.

</details>


_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /mnt/user-data/outputs/isp_backup_monitor.sh
```


<details><summary>Réflexion</summary>

Let me also make it executable and present the file.

</details>


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"SYNTAX OK\n","stderr":""}
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"992 /mnt/user-data/outputs/isp_backup_monitor.sh\n","stderr":""}
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Script de ~990 lignes, syntaxe validée. Voici ce qu'il couvre :

---

## Architecture du script

### Connexion & sécurité
- Support de deux modes d'authentification : `--admin/--password` ou `--credfile` (fichier `user:password` en 600) — le mot de passe n'est **jamais exposé dans `ps aux`**
- Test TCP préalable sur le port ISP avant d'invoquer `dsmadmc`, puis test d'authentification
- Recherche automatique de `dsmadmc` dans les chemins ISP typiques (`/opt/tivoli/tsm/...`)

### Contrôles effectués
| Contrôle | Commande ISP utilisée |
|---|---|
| Statut de chaque nœud | `SELECT … FROM NODES` |
| Dernier backup réel | `SELECT MAX(END_TIME) FROM SUMMARY WHERE ACTIVITY='BACKUP'` |
| Planifications manquées/en échec | `SELECT … FROM EVENTS WHERE STATUS NOT IN (...)` |
| Occupation des pools de stockage | `SELECT … FROM STGPOOLS` |
| Erreurs journal d'activité | `SELECT … FROM ACTLOG WHERE SEVERITY IN ('E','S')` |

### Seuils configurables
```bash
ALERT_DAYS_NO_BACKUP=2     # CRITICAL si pas de backup depuis N jours
WARN_DAYS_OLD_BACKUP=1     # WARNING si backup > N jour
ALERT_POOL_USAGE_PCT=85    # CRITICAL si pool > 85% utilisé
```
Ces seuils sont surchargeables via variables d'environnement **ou** options CLI (`--alert-days`, `--warn-days`, `--pool-alert-pct`).

### Options notables
```bash
--dry-run              # Simulation complète sans aucun appel réel
--domain LINUX_DOM     # Filtrer sur un domaine ISP
--node SRV*            # Filtrer sur un pattern de nœud
--email ops@corp.com   # Rapport envoyé par mail
--format csv|json      # Sortie structurée (extensible)
--actlog-hours 48      # Fenêtre d'analyse du journal
```

### Code de retour compatible monitoring
`0` OK · `1` WARNING · `2` CRITICAL — exploitable directement par **Nagios, Zabbix, Centreon**.

## Utilisateur

ajoute le contrôle de la sauvegarde de la base de donnée IBM Spectrum Protect

## Claude

<details><summary>Réflexion</summary>

The user wants to add a check for the IBM Spectrum Protect database backup. ISP has its own internal database that needs to be backed up separately. I need to add checks for:

1. DB backup status via `QUERY DBBACKUPTRIGGER` or `QUERY DB` 
2. Last database backup via `SELECT * FROM DB` or `QUERY DB FORMAT=DETAILED`
3. Database backup volumes via `QUERY DBVOLUME` or checking `QUERY DB` output
4. The ISP DB backup can be checked with SQL: `SELECT DATE_TIME, TYPE, NUM_PAGES FROM DB_BACKUP_TRIGGERS` or via `QUERY DBBACKUPTRIGGER`


5. I can also query the activity log to find DB backup sessions and check trigger configurations using the database tables directly.

Now I'm going to create a dedicated function that pulls together the last backup timestamp from the activity log, verifies the backup trigger is configured, checks what volumes are available for backups, and queries the overall database size and usage metrics.

</details>


_[Appel outil : view]_


_[Résultat outil]_
```
     1	#!/usr/bin/env bash
     2	# =============================================================================
     3	# Script      : isp_backup_monitor.sh
     4	# Description : Supervision des sauvegardes IBM Spectrum Protect (ISP/TSM)
     5	#               Interroge le serveur ISP via dsmadmc et produit un rapport
     6	#               détaillé sur l'état des sauvegardes de tous les nœuds.
     7	# Compatibilité: AlmaLinux 9 / RHEL 9 — IBM Spectrum Protect 8.x+
     8	# Auteur      : Script généré pour environnement de production
     9	# Version     : 1.0.0
    10	# Usage       : ./isp_backup_monitor.sh [OPTIONS]
    11	#               ./isp_backup_monitor.sh --help
    12	# =============================================================================
    13	
    14	set -euo pipefail
    15	IFS=$'\n\t'
    16	
    17	# =============================================================================
    18	# CONSTANTES & VALEURS PAR DÉFAUT
    19	# =============================================================================
    20	
    21	readonly SCRIPT_NAME=$(basename "$0")
    22	readonly SCRIPT_VERSION="1.0.0"
    23	readonly SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
    24	readonly TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    25	readonly LOG_DIR="${LOG_DIR:-/var/log/isp_monitor}"
    26	readonly REPORT_DIR="${REPORT_DIR:-/var/log/isp_monitor/reports}"
    27	readonly LOG_FILE="${LOG_DIR}/isp_monitor_${TIMESTAMP}.log"
    28	readonly REPORT_FILE="${REPORT_DIR}/isp_report_${TIMESTAMP}.txt"
    29	readonly TMP_DIR=$(mktemp -d /tmp/isp_monitor_XXXXXX)
    30	
    31	# Seuils d'alerte (configurables via variables d'environnement)
    32	# Nombre de jours sans sauvegarde déclenchant une alerte
    33	readonly ALERT_DAYS_NO_BACKUP="${ALERT_DAYS_NO_BACKUP:-2}"
    34	# Nombre de jours pour considérer une sauvegarde comme "ancienne" (warning)
    35	readonly WARN_DAYS_OLD_BACKUP="${WARN_DAYS_OLD_BACKUP:-1}"
    36	# Pourcentage d'occupation du storage poo
…[tronqué]
```


_[Appel outil : view]_


_[Résultat outil]_
```
    31	# Seuils d'alerte (configurables via variables d'environnement)
    32	# Nombre de jours sans sauvegarde déclenchant une alerte
    33	readonly ALERT_DAYS_NO_BACKUP="${ALERT_DAYS_NO_BACKUP:-2}"
    34	# Nombre de jours pour considérer une sauvegarde comme "ancienne" (warning)
    35	readonly WARN_DAYS_OLD_BACKUP="${WARN_DAYS_OLD_BACKUP:-1}"
    36	# Pourcentage d'occupation du storage pool déclenchant une alerte
    37	readonly ALERT_POOL_USAGE_PCT="${ALERT_POOL_USAGE_PCT:-85}"
    38	
    39	# Codes de retour
    40	readonly RC_OK=0
    41	readonly RC_WARNING=1
    42	readonly RC_CRITICAL=2
    43	readonly RC_UNKNOWN=3
    44	
    45	# Codes couleur ANSI (désactivés si pas de TTY)
[993 lines total]
```


_[Appel outil : view]_


_[Résultat outil]_
```
    75	CHECK_SCHEDULES=true
    76	CHECK_OCCUPANCY=true
    77	CHECK_ACTLOG=true
    78	ACTLOG_HOURS=24           # Nombre d'heures d'historique du journal d'activité
    79	
    80	# Compteurs du rapport final
    81	NODES_OK=0
    82	NODES_WARN=0
    83	NODES_CRITICAL=0
    84	NODES_UNKNOWN=0
    85	declare -a REPORT_LINES=()
    86	declare -a SUMMARY_ACTIONS=()
    87	declare -a SUMMARY_ERRORS=()
    88	declare -a SUMMARY_WARNINGS=()
    89	
    90	# =============================================================================
    91	# FONCTIONS UTILITAIRES
    92	# =============================================================================
    93	
    94	# log_msg : Journalise et affiche un message horodaté
    95	# $1 = niveau (INFO|WARN|ERROR|DEBUG|OK)
    96	# $2 = message
    97	log_msg() {
    98	    local level="$1"
    99	    local message="$2"
   100	    local ts
   101	    ts=$(date +"%Y-%m-%d %H:%M:%S")
   102	    local color=""
   103	    local prefix=""
   104	
   105	    case "$level" in
   106	        INFO)   color="${C_BLUE}";   prefix="[INFO ]" ;;
   107	        OK)     color="${C_GREEN}";  prefix="[OK   ]" ;;
   108	        WARN)   color="${C_YELLOW}"; prefix="[WARN ]" ;;
   109	        ERROR)  color="${C_RED}";    prefix="[ERROR]" ;;
   110	        DEBUG)  color="${C_CYAN}";   prefix="[DEBUG]" ;;
   111	        *)      color="";            prefix="[LOG  ]" ;;
   112	    esac
   113	
   114	    # Affichage console (coloré si TTY)
   115	    if [[ "$level" != "DEBUG" ]] || [[ "$VERBOSE" == "true" ]]; then
   116	        echo -e "${color}${ts} ${prefix} ${message}${C_RESET}" >&2
   117	    fi
   118	
   119	    # Journalisation fichier (sans codes ANSI)
   120	    echo "${ts} ${prefix} ${message}" >> "${LOG_FILE}" 2>/dev/null || true
   121	}
   122	
   123	# die : Affiche une erreur fatale, nettoie et quitte
   124	die() {
   125	    log_msg "ERROR" "$1"
   126	    SUMMARY_ERRORS+=("FATAL: $1")
   127	    cleanup
   128	    exit "${RC_CRITICAL}
…[tronqué]
```


_[Appel outil : view]_


_[Résultat outil]_
```
   175	${C_BOLD}OPTIONS DE FILTRAGE${C_RESET}
   176	    -d, --domain DOMAIN       Filtrer sur un domaine ISP spécifique
   177	    -n, --node PATTERN        Filtrer sur un nœud ou pattern (ex: SRV*, LINUX*)
   178	
   179	${C_BOLD}OPTIONS DE CONTRÔLES${C_RESET}
   180	        --no-schedules        Ne pas vérifier les planifications
   181	        --no-occupancy        Ne pas vérifier l'occupation des pools
   182	        --no-actlog           Ne pas consulter le journal d'activité
   183	        --actlog-hours N      Heures d'historique du journal (défaut: 24)
   184	
   185	${C_BOLD}OPTIONS DE SEUILS${C_RESET}
   186	        --alert-days N        Jours sans backup = CRITICAL (défaut: ${ALERT_DAYS_NO_BACKUP})
   187	        --warn-days N         Jours sans backup = WARNING  (défaut: ${WARN_DAYS_OLD_BACKUP})
   188	        --pool-alert-pct N    % occupation pool = CRITICAL (défaut: ${ALERT_POOL_USAGE_PCT})
   189	
   190	${C_BOLD}OPTIONS DE SORTIE${C_RESET}
   191	    -f, --format FORMAT       Format de sortie : text | csv | json (défaut: text)
   192	    -o, --output FILE         Écrire le rapport dans FILE (défaut: ${REPORT_DIR}/...)
   193	        --email TO            Envoyer le rapport par email à TO
   194	        --email-from FROM     Expéditeur email (défaut: ${EMAIL_FROM})
   195	
   196	${C_BOLD}OPTIONS GÉNÉRALES${C_RESET}
   197	        --dry-run             Simulation : affiche les commandes sans les exécuter
   198	    -v, --verbose             Mode verbeux (affiche les sorties brutes dsmadmc)
   199	    -h, --help                Afficher cette aide
   200	
   201	${C_BOLD}VARIABLES D'ENVIRONNEMENT${C_RESET}
   202	    ISP_SERVER, ISP_ADMIN, ISP_PASSWORD   Connexion au serveur
   203	    LOG_DIR                               Répertoire des logs (défaut: /var/log/isp_monitor)
   204	    REPORT_DIR                            Répertoire des rapports
   205	    ALERT_DAYS_NO_BACKUP, WARN_DAYS_OLD_BACKUP, ALERT_POOL_USAGE_PCT
   206	
   207	${C_BOLD}EXEMPLES
…[tronqué]
```


_[Appel outil : view]_


_[Résultat outil]_
```
   690	# =============================================================================
   691	# ANALYSE PRINCIPALE DES NŒUDS
   692	# =============================================================================
   693	
   694	analyze_nodes() {
   695	    log_msg "INFO" "Analyse des sauvegardes par nœud..."
   696	
   697	    # Récupérer la liste des nœuds
   698	    local nodes_raw
   699	    nodes_raw=$(query_nodes) || die "Impossible de récupérer la liste des nœuds ISP."
   700	
   701	    if [[ -z "${nodes_raw}" ]]; then
   702	        log_msg "WARN" "Aucun nœud trouvé (vérifier le filtre --domain / --node)."
   703	        SUMMARY_WARNINGS+=("Aucun nœud retourné par le serveur ISP — vérifier les filtres")
   704	        return
   705	    fi
   706	
   707	    local total_nodes
   708	    total_nodes=$(echo "${nodes_raw}" | grep -c ',' || echo 1)
   709	    log_msg "INFO" "${total_nodes} nœud(s) à analyser."
   710	
   711	    # En-têtes du tableau de rapport
   712	    add_report_line ""
   713	    add_report_line "$(print_separator '=')"
   714	    add_report_line "STATUT DES SAUVEGARDES PAR NŒUD"
   715	    add_report_line "$(print_separator '=')"
   716	    add_report_line "$(printf '%-7s %-25s %-15s %-20s %-22s %-8s' \
   717	                       'STATUT' 'NŒUD' 'PLATFORM' 'DOMAINE' 'DERNIER BACKUP' 'VERROU')"
   718	    add_report_line "$(print_separator '-')"
   719	
   720	    local current_date_epoch
   721	    current_date_epoch=$(date +%s)
   722	
   723	    # Boucle sur chaque nœud
   724	    while IFS=',' read -r node_name platform domain lastacc_time tcp_addr contact locked; do
   725	        # Nettoyage des champs
   726	        node_name=$(echo "$node_name"  | xargs)
   727	        platform=$(echo "$platform"    | xargs)
   728	        domain=$(echo "$domain"        | xargs)
   729	        lastacc_time=$(echo "$lastacc_time" | xargs)
   730	        locked=$(echo "$locked"        | xargs)
   731	
   732	        # Ignorer les lignes vides ou d'en
…[tronqué]
```


<details><summary>Réflexion</summary>

Now I have a full picture of the script. I need to add:

1. New constants for DB backup thresholds
2. New global variable `CHECK_DB_BACKUP=true`
3. New CLI options `--no-db-backup`, `--db-alert-hours`, `--db-warn-hours` in usage and parse_args
4. The `check_isp_db_backup()` function — the main addition, which will:
   - Query `QUERY DB FORMAT=DETAILED` for DB size, capacity, used pages, free pages
   - Query `SELECT * FROM DB` for DB stats
   - Query backup trigger configuration and last backup time from the SUMMARY table
   - Check backup volume history and trigger mode (journal-based or schedule-based)
   - Alert if no backup occurred within the configured threshold, if the trigger is disabled, or if log utilization is too high

5. Wire it into `main()` after `check_isp_connectivity` or before `analyze_nodes`

Now I'm looking at the specific database queries I'll need — pulling detailed DB stats like page counts and buffer pool metrics, querying the volume history for backup records, and checking the trigger configuration table to understand the backup setup and last execution time. _ENABLED
- `SELECT NODE_NAME, END_TIME, BYTES, SUCCESSFUL FROM SUMMARY WHERE ACTIVITY='DBBACKUP' ORDER BY END_TIME DESC` — summary of DB backup sessions
- `QUERY DBVOLUME` — volumes used for DB backup

The key fields in `QUERY DB` output:
- Total pages, used pages, free pages
- Log utilization %
- Buffer pool hit ratio

For `DBBACKUPTRIGGER`:
- `SELECT TRIGGER_NAME, LAST_BACKUP_DATE, PAGES_CHANGED, TRIGGER_ENABLED, BACKUP_DEVCLASS` FROM DBBACKUPTRIGGER

For the volume history:
- `SELECT DATE_TIME, TYPE, HIGH_LEVEL, NUM_VOLUMES FROM VOLUMEHISTORY WHERE TYPE IN ('DBBACKUP','DBBACKUPFULL','DBBACKUPINC','R') ORDER BY DATE_TIME DESC`

Now I'm outlining the backup check function: it'll gather database statistics, retrieve the most recent backup sessions, pull the trigger configuration, and examine volume history. Then I'll calculate how long it's been since the last backup and trigger alerts for critical conditions like missing backups, excessive log utilization, insufficient free space, or disabled triggers. I'm setting the threshold at 24 hours without a backup since the ISP database should be backed up daily at minimum, ideally whenever the logs grow by around 50MB.

Now I'm defining the alert thresholds: 24 hours without a backup triggers a critical alert, 12 hours generates a warning, log utilization above 80% warrants an alert due to ISP suspension risk, and database usage exceeding 85% also triggers an alert. I'll now write out the complete patch.

</details>

J'ai bien lu le script dans son intégralité. Je vais maintenant appliquer les modifications en 5 patches ciblés : constantes, variables globales, usage, parse_args, fonction principale, et main().

_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```

Maintenant, j'insère la grande fonction `check_isp_db_backup()` juste avant `generate_report()` :

_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"SYNTAX OK\n1390 /mnt/user-data/outputs/isp_backup_monitor.sh\n","stderr":""}
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"22:readonly SCRIPT_VERSION=\"1.1.0\"\n43:readonly ALERT_HOURS_NO_DB_BACKUP=\"${ALERT_HOURS_NO_DB_BACKUP:-24}\"\n45:readonly WARN_HOURS_NO_DB_BACKUP=\"${WARN_HOURS_NO_DB_BACKUP:-12}\"\n47:readonly ALERT_DB_USAGE_PCT=\"${ALERT_DB_USAGE_PCT:-85}\"\n50:readonly ALERT_DB_LOG_PCT=\"${ALERT_DB_LOG_PCT:-80}\"\n91:CHECK_DB_BACKUP=true      # Vérifier la sauvegarde de la base de données ISP\n176:${C_BOLD}${SCRIPT_NAME} v${SCRIPT_VERSION}${C_RESET} — Supervision des sauvegardes IBM Spectrum Protect\n197:        --no-db-backup        Ne pas vérifier la sauvegarde de la base ISP\n204:        --db-alert-hours N    Heures sans backup DB = CRITICAL   (défaut: ${ALERT_HOURS_NO_DB_BACKUP})\n205:        --db-warn-hours N     Heures sans backup DB = WARNING    (défaut: ${WARN_HOURS_NO_DB_BACKUP})\n206:        --db-usage-pct N      % occupation DB = CRITICAL         (défaut: ${ALERT_DB_USAGE_PCT})\n207:        --db-log-pct N        % utilisation log DB = CRITICAL    (défaut: ${ALERT_DB_LOG_PCT})\n225:    ALERT_HOURS_NO_DB_BACKUP, WARN_HOURS_NO_DB_BACKUP\n226:    ALERT_DB_USAGE_PCT, ALERT_DB_LOG_PCT\n262:               --no-db-backup) CHECK_DB_BACKUP=false; shift   ;;\n267:               --db-alert-hours) ALERT_HOURS_NO_DB_BACKUP=\"$2\"; shift 2 ;;\n268:               --db-warn-hours)  WARN_HOURS_NO_DB_BACKUP=\"$2\";  shift 2 ;;\n269:               --db-usage-pct)   ALERT_DB_USAGE_PCT=\"$2\";       shift 2 ;;\n270:               --db-log-pct)     ALERT_DB_LOG_PCT=\"$2\";         shift 2 ;;\n846:#   1. DBBACKUPTRIGGER : backup automatique déclenché dès qu'un seuil de\n852:#   B) Dernier backup réel (table SUMMARY, activité DBBACKUP)\n853:#   C) Historique des volumes de backup DB (VOLUMEHISTORY)\n854:#   D) Configuration du trigger de backup automatique (DBBACKUPTRIGGER)\n858:check_isp_db_backup() {\n859:    log_msg \"INFO\" \"Vérification de la base de données ISP (DBBACKUP)...\"\n922:        if [[ \"${db_usage_int}\" -ge \"${ALERT_DB_USAGE_PCT}\" ]] 2>/dev/null
…[tronqué]
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Script mis à jour — version 1.1.0, 1390 lignes, syntaxe validée.

---

## Ce qui a été ajouté : `check_isp_db_backup()`

La fonction est découpée en **4 blocs distincts**, exécutés dans l'ordre de criticité décroissante.

### A — État et capacité de la base DB2 embarquée
Interroge la vue `DB` pour extraire pages totales/utilisées/libres, taille du filesystem, **% d'utilisation du journal (log)** et taux de hit du buffer pool.

Le journal est le cas le plus **critique** : s'il sature, ISP émet `ANR4515E` et **suspend immédiatement toutes les opérations**. Le script affiche dans ce cas un message d'action immédiate avec la commande corrective.

```
Seuil log CRITICAL : 80%  (--db-log-pct)
Seuil espace CRITICAL : 85%  (--db-usage-pct)
```

### B — Dernier backup réel (`SUMMARY`, `ACTIVITY='DBBACKUP'`)
Récupère les 5 derniers backups DB en distinguant **FULL vs INCREMENTAL**, calcule l'ancienneté en heures et alerte si :
- Aucun backup jamais → **CRITICAL** avec commande corrective
- Uniquement des INCR sans FULL → **WARNING** (restauration autonome impossible)
- Backup trop ancien → CRITICAL ou WARNING selon les seuils configurés

```
Seuil CRITICAL : 24h  (--db-alert-hours)
Seuil WARNING  : 12h  (--db-warn-hours)
```

### C — Volumes enregistrés (`VOLUMEHISTORY`)
Vérifie que des volumes de type `DBBACKUP`, `DBBACKUPFULL`, `DBBACKUPINCR` existent dans l'historique avec leur DEVCLASS. Alerte si vide — signe que les backups DB n'ont jamais été configurés ou que la VOLUMEHISTORY a été purgée.

### D — Trigger automatique (`DBBACKUPTRIGGER`)
Contrôle si un trigger de backup automatique est défini et **actif**. En l'absence de trigger, tout repose sur une planification manuelle — le script signale ce risque et affiche la commande `DEFINE DBBACKUPTRIGGER` recommandée.

## Utilisateur

ajoute l'affichage de la liste des volumes  destroyed, unavailable, ou read only

## Claude

<details><summary>Réflexion</summary>

The user wants to add a check for volumes with status DESTROYED, UNAVAILABLE, or READ ONLY. I need to add a new function and wire it into main(). Let me read the relevant parts of the script first.

</details>


_[Appel outil : view]_


_[Résultat outil]_
```
    78	ISP_PORT="1500"
    79	ISP_ADMIN=""
    80	ISP_PASSWORD=""
    81	ISP_CREDFILE=""           # Fichier de credentials (alternative au couple user/pass)
    82	DOMAIN_FILTER=""          # Filtrer sur un domaine ISP spécifique
    83	NODE_FILTER=""            # Filtrer sur un ou plusieurs nœuds (pattern)
    84	OUTPUT_FORMAT="text"      # text | csv | json
    85	SEND_EMAIL=false
    86	EMAIL_TO=""
    87	EMAIL_FROM="isp-monitor@$(hostname -f)"
    88	CHECK_SCHEDULES=true
    89	CHECK_OCCUPANCY=true
    90	CHECK_ACTLOG=true
    91	CHECK_DB_BACKUP=true      # Vérifier la sauvegarde de la base de données ISP
    92	ACTLOG_HOURS=24           # Nombre d'heures d'historique du journal d'activité
    93	
    94	# Compteurs du rapport final
    95	NODES_OK=0
    96	NODES_WARN=0
    97	NODES_CRITICAL=0
    98	NODES_UNKNOWN=0
    99	declare -a REPORT_LINES=()
   100	declare -a SUMMARY_ACTIONS=()
[1391 lines total]
```


_[Appel outil : view]_


_[Résultat outil]_
```
   700	            scheduled=$(echo "$scheduled" | xargs)
   701	            status=$(echo "$status" | xargs)
   702	            reason=$(echo "$reason" | xargs)
   703	
   704	            local line
   705	            line=$(printf '%-25s %-25s %-20s %-15s %-12s' \
   706	                           "${node}" "${sched}" "${scheduled}" "${status}" "${reason}")
   707	            add_report_line "MISSED | ${line}"
   708	            SUMMARY_ERRORS+=("Planification manquée : ${node} / ${sched} [${status}]")
   709	            NODES_CRITICAL=$((NODES_CRITICAL + 1))
   710	        done <<< "${missed_output}"
   711	    fi
   712	
   713	    SUMMARY_ACTIONS+=("Vérification planifications : terminée")
   714	}
   715	
   716	# =============================================================================
   717	# ANALYSE PRINCIPALE DES NŒUDS
   718	# =============================================================================
   719	
   720	analyze_nodes() {
   721	    log_msg "INFO" "Analyse des sauvegardes par nœud..."
   722	
   723	    # Récupérer la liste des nœuds
   724	    local nodes_raw
   725	    nodes_raw=$(query_nodes) || die "Impossible de récupérer la liste des nœuds ISP."
   726	
   727	    if [[ -z "${nodes_raw}" ]]; then
   728	        log_msg "WARN" "Aucun nœud trouvé (vérifier le filtre --domain / --node)."
   729	        SUMMARY_WARNINGS+=("Aucun nœud retourné par le serveur ISP — vérifier les filtres")
   730	        return
   731	    fi
   732	
   733	    local total_nodes
   734	    total_nodes=$(echo "${nodes_raw}" | grep -c ',' || echo 1)
   735	    log_msg "INFO" "${total_nodes} nœud(s) à analyser."
   736	
   737	    # En-têtes du tableau de rapport
   738	    add_report_line ""
   739	    add_report_line "$(print_separator '=')"
   740	    add_report_line "STATUT DES SAUVEGARDES PAR NŒUD"
   741	    add_report_line "$(print_separator '=')"
   742	    add_report_line "$(printf '%-7s %-25s %-15s %-20s %-22s %-8s' \
   743	                       '
…[tronqué]
```


_[Appel outil : view]_


_[Résultat outil]_
```
   610	        local line
   611	        line=$(printf '%-30s %-10s %-10s %-12s %-10s' \
   612	                       "${pool_name}" "${pct_util}%" "${pct_migr}%" \
   613	                       "${stgtype}" "${devclass}")
   614	        add_report_line "${status_text} | ${line}"
   615	
   616	        log_msg "$([ "$status_text" = "OK" ] && echo OK || echo WARN)" \
   617	                "Pool ${pool_name} : ${pct_util}% utilisé"
   618	    done <<< "${pool_output}"
   619	
   620	    SUMMARY_ACTIONS+=("Vérification des pools de stockage : terminée")
   621	}
   622	
   623	# =============================================================================
   624	# VÉRIFICATION DU JOURNAL D'ACTIVITÉ (ACTLOG)
   625	# =============================================================================
   626	
   627	check_activity_log() {
   628	    log_msg "INFO" "Consultation du journal d'activité (${ACTLOG_HOURS}h)..."
   629	
   630	    local since_date
   631	    since_date=$(date -d "${ACTLOG_HOURS} hours ago" "+%Y-%m-%d %H:%M:%S" 2>/dev/null || \
   632	                 date -v-${ACTLOG_HOURS}H "+%Y-%m-%d %H:%M:%S" 2>/dev/null)
   633	
   634	    # Récupérer les erreurs critiques du journal d'activité ISP
   635	    local actlog_errors
   636	    actlog_errors=$(run_dsmadmc "SELECT DATE_TIME,SEVERITY,MSGNO,MESSAGE \
   637	                                  FROM ACTLOG \
   638	                                  WHERE DATE_TIME >= '${since_date}' \
   639	                                  AND SEVERITY IN ('E','S') \
   640	                                  ORDER BY DATE_TIME DESC" 2>/dev/null) || {
   641	        log_msg "WARN" "Journal d'activité inaccessible"
   642	        return 1
   643	    }
   644	
   645	    if [[ -z "${actlog_errors}" ]]; then
   646	        log_msg "OK" "Aucune erreur/sévère dans le journal d'activité des ${ACTLOG_HOURS} dernières heures."
   647	        add_report_line ""
   648	        add_report_line "JOURNAL D'ACTIVITÉ (${ACTLOG_HOURS}h) : 
…[tronqué]
```


_[Appel outil : view]_


_[Résultat outil]_
```
  1338	
  1339	main() {
  1340	    # Affichage de la bannière
  1341	    echo -e "${C_BOLD}"
  1342	    echo "╔══════════════════════════════════════════════════════╗"
  1343	    echo "║   IBM Spectrum Protect — Supervision des Sauvegardes  ║"
  1344	    echo "║   Version ${SCRIPT_VERSION}  — $(date +"%d/%m/%Y %H:%M")                ║"
  1345	    echo "╚══════════════════════════════════════════════════════╝"
  1346	    echo -e "${C_RESET}"
  1347	
  1348	    [[ "$DRY_RUN" == "true" ]] && \
  1349	        log_msg "WARN" "MODE DRY-RUN ACTIVÉ — aucune modification ne sera effectuée"
  1350	
  1351	    # 1. Parsing des arguments CLI
  1352	    parse_args "$@"
  1353	
  1354	    # 2. Vérification des pré-conditions système
  1355	    check_prerequisites
  1356	
  1357	    # 3. Test de connectivité au serveur ISP
  1358	    check_isp_connectivity
  1359	
  1360	    # 4. Vérification de la base de données ISP (priorité haute — avant les nœuds)
  1361	    #    Si la DB ISP est compromise, toutes les sauvegardes deviennent inutiles.
  1362	    [[ "$CHECK_DB_BACKUP" == "true" ]] && check_isp_db_backup
  1363	
  1364	    # 5. Analyse des nœuds et de l'état des sauvegardes
  1365	    analyze_nodes
  1366	
  1367	    # 6. Vérification des planifications manquées (si activé)
  1368	    [[ "$CHECK_SCHEDULES" == "true" ]] && check_schedules
  1369	
  1370	    # 7. Vérification des pools de stockage (si activé)
  1371	    [[ "$CHECK_OCCUPANCY" == "true" ]] && check_storage_pools
  1372	
  1373	    # 8. Consultation du journal d'activité (si activé)
  1374	    [[ "$CHECK_ACTLOG" == "true" ]] && check_activity_log
  1375	
  1376	    # 9. Génération et affichage/sauvegarde du rapport
  1377	    generate_report
  1378	
  1379	    # 10. Code de sortie global (exploitable par Nagios/Zabbix/etc.)
  1380	    local exit_code
  1381	    compute_exit_code; exit_code=$?
  1382	
  1383	    log_msg "INFO" "Script terminé — Code de retour : ${exit_code} \
  1384	(0=OK, 1=WARNING, 2=CRITICAL)"
  1
…[tronqué]
```


<details><summary>Réflexion</summary>

Now I have a complete picture. I need to:
1. Add `CHECK_VOLUMES=true` global variable
2. Add `--no-volumes` option in usage and parse_args
3. Add the `check_problem_volumes()` function (after `check_storage_pools`)
4. Wire it into `main()` as step 8 (before check_activity_log)
5. Bump version to 1.2.0

The key query for ISP volumes with problematic states:
- In ISP, volumes have an ACCESS field: READWRITE, READONLY, UNAVAILABLE, DESTROYED, OFFSITE, OFFSITEEMPTY


- I'll query the VOLUMES table for volumes with ACCESS in DESTROYED, UNAVAILABLE, or READONLY states, plus check for FULL status volumes that are unavailable or destroyed since those are critical for restores.
- For each problematic volume, I'll display the name, pool, device class, access state, status, utilization percentage, and last write date, then categorize them by severity: DESTROYED and UNAVAILABLE are critical (data loss or inaccessibility), while READONLY is a warning (write-blocked but data intact).
- I should also account for the underlying storage type—disk-based pools with filesystem issues versus tape-based pools where DESTROYED might indicate physical media damage.

</details>

J'ai tout ce qu'il me faut. Je vais ajouter : la variable globale, l'option CLI, la fonction `check_problem_volumes()`, et le câblage dans `main()`.

_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```

Maintenant j'insère la fonction entre `check_storage_pools` et `check_activity_log` :

_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : str_replace]_


_[Résultat outil]_
```
Successfully replaced string in /mnt/user-data/outputs/isp_backup_monitor.sh
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"SYNTAX OK\n1685 /mnt/user-data/outputs/isp_backup_monitor.sh\n","stderr":""}
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"92:CHECK_VOLUMES=true        # Vérifier les volumes en état dégradé (DESTROYED/UNAVAILABLE/READONLY)\n199:        --no-volumes          Ne pas vérifier les volumes en état dégradé\n265:               --no-volumes)   CHECK_VOLUMES=false;   shift   ;;\n634:#   DESTROYED   — Volume définitivement inutilisable (erreur physique, cartouche\n640:#   UNAVAILABLE — Volume temporairement inaccessible (éjectée de la librairie,\n647:#   READONLY    — Volume accessible en lecture uniquement. ISP peut restaurer\n659:check_problem_volumes() {\n660:    log_msg \"INFO\" \"Vérification des volumes en état dégradé (DESTROYED/UNAVAILABLE/READONLY)...\"\n673:    #   ACCESS          : état d'accès — DESTROYED / UNAVAILABLE / READONLY\n684:WHERE ACCESS IN ('DESTROYED','UNAVAILABLE','READONLY') \\\n695:    local cnt_destroyed=0\n696:    local cnt_unavailable=0\n697:    local cnt_readonly=0\n704:        log_msg \"OK\" \"Aucun volume DESTROYED, UNAVAILABLE ou READONLY détecté.\"\n717:            DESTROYED)   cnt_destroyed=$((cnt_destroyed + 1))   ;;\n718:            UNAVAILABLE) cnt_unavailable=$((cnt_unavailable + 1)) ;;\n719:            READONLY)    cnt_readonly=$((cnt_readonly + 1))     ;;\n732:    add_report_line \"$(printf '  %-15s %s' 'DESTROYED  :' \"${cnt_destroyed} volume(s)  — données IRRÉCUPÉRABLES\")\"\n733:    add_report_line \"$(printf '  %-15s %s' 'UNAVAILABLE:' \"${cnt_unavailable} volume(s) — données INACCESSIBLES\")\"\n734:    add_report_line \"$(printf '  %-15s %s' 'READONLY   :' \"${cnt_readonly} volume(s)   — écriture impossible\")\"\n739:    if [[ $((cnt_destroyed + cnt_unavailable)) -gt 0 ]]; then\n740:        NODES_CRITICAL=$((NODES_CRITICAL + cnt_destroyed + cnt_unavailable))\n742:    if [[ $cnt_readonly -gt 0 ]]; then\n743:        NODES_WARN=$((NODES_WARN + cnt_readonly))\n748:    # Ordre : DESTROYED → UNAVAILABLE → READONLY\n775:                DESTROYED)\n776:                    add_report_line \"  ✗ [CRITICAL] DESTROYED — Données définit
…[tronqué]
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Version 1.2.0 — 1685 lignes, syntaxe validée.

---

## Ce qui a été ajouté : `check_problem_volumes()`

La fonction est structurée en trois phases.

### Phase 1 — Comptage et résumé par catégorie
Avant d'afficher quoi que ce soit, le script parcourt une première fois les résultats pour produire un en-tête synthétique :

```
DESTROYED  : 2 volume(s)  — données IRRÉCUPÉRABLES
UNAVAILABLE: 1 volume(s)  — données INACCESSIBLES
READONLY   : 3 volume(s)  — écriture impossible
Avec données: 4 volume(s) contiennent des données non vides
```

### Phase 2 — Listing détaillé, trié par sévérité décroissante
Les volumes sont affichés dans l'ordre `DESTROYED → UNAVAILABLE → READONLY`. Chaque changement de catégorie produit un bloc contextuel avec le diagnostic et la **commande corrective ISP** exacte :

| État | Sévérité | Action corrective affichée |
|---|---|---|
| `DESTROYED` | **CRITICAL** | `QUERY CONTENT` puis `DELETE VOLUME … DISCARDDATA=YES` |
| `UNAVAILABLE` | **CRITICAL** | Vérifier librairie/filesystem, puis `UPDATE VOLUME … ACCESS=READWRITE` |
| `READONLY` | **WARNING** | `UPDATE VOLUME … ACCESS=READWRITE` si non intentionnel |

Le flag `◄ DONNÉES ACTIVES` est apposé sur chaque ligne dont le volume est non vide (`PCT_UTILIZED > 0` et `STATUS != EMPTY`), signalant un risque direct sur la restorabilité. Seuls ces volumes alimentent le résumé final (`SUMMARY_ERRORS` / `SUMMARY_WARNINGS`).

### Phase 3 — Croisement avec VOLUMEHISTORY (backup DB ISP)
Uniquement si des volumes DESTROYED ou UNAVAILABLE ont été détectés, un croisement est effectué avec `VOLUMEHISTORY` pour vérifier si ces volumes hébergent un backup de la base ISP. Si c'est le cas, un encadré **ALERTE MAXIMALE** est affiché — la restauration du catalogue ISP pourrait être impossible.
