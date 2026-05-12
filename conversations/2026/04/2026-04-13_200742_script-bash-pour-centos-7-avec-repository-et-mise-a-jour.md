---
uuid: d793ecc9-4bd2-46db-bcab-9cb17e26375f
title: "Script bash pour CentOS 7 avec repository et mise à jour"
date: 2026-04-13
created_at: 2026-04-13T20:07:42.349082+00:00
updated_at: 2026-04-13T20:16:05.226913+00:00
source: claude.ai
---

# Script bash pour CentOS 7 avec repository et mise à jour

## Utilisateur

fais un script bash qui récupère la version de l'OS si la distribution est un centos 7 le script installe un nouveau repository .repo , puis lance un dnf update

## Claude

<details><summary>Réflexion</summary>

The user wants a bash script that:
1. Detects the OS version
2. If CentOS 7, installs a new .repo repository
3. Then runs dnf update

Let me write a comprehensive bash script following the user's preferences (AlmaLinux 9 compatible, French comments, functions, validation, error handling, summary report).

Wait - CentOS 7 uses `yum`, not `dnf`. But the user explicitly asks for `dnf update`. CentOS 7 doesn't have dnf by default (it has yum), but dnf can be installed on CentOS 7. I'll handle this - either install dnf first or use yum. 

I need to clarify the approach: since the user specifically requests `dnf update` but CentOS 7 traditionally uses yum, I'll install dnf first if it's not available, then proceed with the update. The script will detect CentOS 7, add the repository, ensure dnf is installed, and run the update command.

</details>

```bash
#!/usr/bin/env bash
# =============================================================================
# Script       : setup_centos7_repo_and_update.sh
# Description  : Détecte la version de l'OS. Si CentOS 7, installe un
#                dépôt personnalisé (.repo) puis lance une mise à jour
#                complète via dnf (installé si absent).
# Auteur       : Production Script
# Compatible   : CentOS 7
# Usage        : sudo ./setup_centos7_repo_and_update.sh
# =============================================================================

set -euo pipefail
IFS=$'\n\t'

# =============================================================================
# CONFIGURATION — À ADAPTER SELON VOTRE ENVIRONNEMENT
# =============================================================================

# Nom du fichier .repo qui sera créé dans /etc/yum.repos.d/
readonly REPO_FILE_NAME="mon-repo-custom.repo"

# Chemin de destination des fichiers .repo sur le système
readonly REPO_DIR="/etc/yum.repos.d"

# Contenu du dépôt à créer (remplacez l'URL et les paramètres selon vos besoins)
readonly REPO_CONTENT="[mon-repo-custom]
name=Mon Dépôt Personnalisé - CentOS 7
baseurl=https://example.com/repo/centos/7/x86_64/
enabled=1
gpgcheck=1
gpgkey=https://example.com/repo/RPM-GPG-KEY-custom
metadata_expire=6h"

# Fichier de log pour tracer toutes les actions du script
readonly LOG_FILE="/var/log/setup_centos7_repo.log"

# Fichier temporaire utilisé pour capturer les sorties intermédiaires
TMP_OUTPUT=$(mktemp /tmp/setup_repo_XXXXXX.tmp)

# =============================================================================
# VARIABLES DE SUIVI — Utilisées pour le rapport final
# =============================================================================

ACTIONS_REALISEES=()   # Liste des étapes réussies
ACTIONS_ECHOUEES=()    # Liste des étapes en échec
AVERTISSEMENTS=()      # Recommandations ou points d'attention

# =============================================================================
# FONCTIONS UTILITAIRES
# =============================================================================

# -----------------------------------------------------------------------------
# log_info : Affiche un message d'information horodaté dans la console et
#            dans le fichier de log.
# -----------------------------------------------------------------------------
log_info() {
    local message="$1"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\e[32m[INFO]\e[0m  [${timestamp}] ${message}" | tee -a "${LOG_FILE}"
}

# -----------------------------------------------------------------------------
# log_warn : Affiche un avertissement (non bloquant) et l'enregistre dans
#            le fichier de log.
# -----------------------------------------------------------------------------
log_warn() {
    local message="$1"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\e[33m[WARN]\e[0m  [${timestamp}] ${message}" | tee -a "${LOG_FILE}"
    AVERTISSEMENTS+=("${message}")
}

# -----------------------------------------------------------------------------
# log_error : Affiche une erreur critique dans la console et dans le log.
# -----------------------------------------------------------------------------
log_error() {
    local message="$1"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\e[31m[ERREUR]\e[0m [${timestamp}] ${message}" | tee -a "${LOG_FILE}"
    ACTIONS_ECHOUEES+=("${message}")
}

# -----------------------------------------------------------------------------
# cleanup : Supprime les fichiers temporaires créés par le script.
#           Appelée automatiquement à la sortie via le trap EXIT.
# -----------------------------------------------------------------------------
cleanup() {
    if [[ -f "${TMP_OUTPUT}" ]]; then
        rm -f "${TMP_OUTPUT}"
        # Pas de log ici car la sortie peut déjà être fermée
    fi
}
trap cleanup EXIT

# =============================================================================
# FONCTION : verifier_privileges
# Vérifie que le script est exécuté avec les droits root, indispensables
# pour installer des paquets et modifier /etc/yum.repos.d/.
# =============================================================================
verifier_privileges() {
    log_info "Vérification des privilèges d'exécution..."

    if [[ "${EUID}" -ne 0 ]]; then
        log_error "Ce script doit être exécuté en tant que root (ou via sudo)."
        exit 1
    fi

    log_info "Privilèges root confirmés."
    ACTIONS_REALISEES+=("Vérification des privilèges root : OK")
}

# =============================================================================
# FONCTION : verifier_os
# Lit /etc/os-release (méthode standard et portable) pour identifier la
# distribution et sa version majeure.
# Retourne 0 si CentOS 7, 1 sinon (le script s'arrête proprement).
# =============================================================================
verifier_os() {
    log_info "Détection de la distribution et de la version de l'OS..."

    # Vérification de l'existence du fichier de description de l'OS
    if [[ ! -f /etc/os-release ]]; then
        log_error "Fichier /etc/os-release introuvable. Impossible de détecter l'OS."
        exit 1
    fi

    # Chargement des variables de l'OS dans l'environnement courant
    # (ex: ID, VERSION_ID, PRETTY_NAME, etc.)
    # shellcheck source=/dev/null
    source /etc/os-release

    local os_id="${ID:-inconnu}"
    local os_version="${VERSION_ID:-inconnu}"
    # Extraction de la version majeure uniquement (ex: "7.9" → "7")
    local os_version_major
    os_version_major=$(echo "${os_version}" | cut -d'.' -f1)

    log_info "Distribution détectée : ${PRETTY_NAME:-${os_id} ${os_version}}"
    log_info "  → ID        : ${os_id}"
    log_info "  → Version   : ${os_version} (majeure : ${os_version_major})"

    # Vérification stricte : on n'agit que sur CentOS 7
    if [[ "${os_id,,}" != "centos" ]]; then
        log_warn "Distribution non supportée : '${os_id}'. Ce script cible uniquement CentOS 7."
        log_warn "Aucune modification n'a été apportée au système."
        afficher_rapport
        exit 0
    fi

    if [[ "${os_version_major}" != "7" ]]; then
        log_warn "Version CentOS non supportée : '${os_version}'. Ce script cible uniquement CentOS 7."
        log_warn "Aucune modification n'a été apportée au système."
        afficher_rapport
        exit 0
    fi

    log_info "OS validé : CentOS 7 → poursuite du script."
    ACTIONS_REALISEES+=("Détection OS : CentOS ${os_version} confirmé")
}

# =============================================================================
# FONCTION : installer_dnf
# CentOS 7 utilise 'yum' par défaut. Dnf est disponible via les dépôts EPEL
# ou via le paquet 'dnf' directement. On vérifie sa présence et on l'installe
# si nécessaire, car le script a pour objectif de lancer 'dnf update'.
# =============================================================================
installer_dnf() {
    log_info "Vérification de la présence de dnf..."

    if command -v dnf &>/dev/null; then
        local dnf_version
        dnf_version=$(dnf --version 2>/dev/null | head -1)
        log_info "dnf est déjà installé : ${dnf_version}"
        ACTIONS_REALISEES+=("dnf : déjà présent (${dnf_version})")
        return 0
    fi

    log_info "dnf absent — installation via yum..."

    # Pré-condition : yum doit être disponible pour bootstrapper dnf
    if ! command -v yum &>/dev/null; then
        log_error "Ni dnf ni yum ne sont disponibles. Impossible de continuer."
        exit 1
    fi

    # Installation du paquet dnf depuis les dépôts CentOS 7 standards
    if yum install -y dnf >> "${LOG_FILE}" 2>&1; then
        log_info "dnf installé avec succès."
        ACTIONS_REALISEES+=("Installation de dnf via yum : OK")
    else
        log_error "Échec de l'installation de dnf via yum."
        exit 1
    fi

    # Post-validation : s'assurer que dnf est bien fonctionnel
    if ! command -v dnf &>/dev/null; then
        log_error "dnf introuvable après installation. Vérifiez les dépôts yum disponibles."
        exit 1
    fi
}

# =============================================================================
# FONCTION : installer_repo
# Crée le fichier .repo dans /etc/yum.repos.d/ s'il n'existe pas déjà.
# En cas d'écrasement (fichier existant), une sauvegarde horodatée est
# réalisée pour permettre un rollback manuel si nécessaire.
# =============================================================================
installer_repo() {
    local repo_path="${REPO_DIR}/${REPO_FILE_NAME}"

    log_info "Installation du dépôt : ${repo_path}"

    # Vérification que le répertoire des dépôts existe
    if [[ ! -d "${REPO_DIR}" ]]; then
        log_error "Répertoire ${REPO_DIR} introuvable. L'installation de yum/rpm semble corrompue."
        exit 1
    fi

    # Si le fichier .repo existe déjà, on crée une sauvegarde avant tout
    # modification, permettant une restauration manuelle en cas de problème.
    if [[ -f "${repo_path}" ]]; then
        local backup_path="${repo_path}.bak.$(date '+%Y%m%d_%H%M%S')"
        log_warn "Le fichier ${repo_path} existe déjà. Sauvegarde → ${backup_path}"
        cp -p "${repo_path}" "${backup_path}"
        AVERTISSEMENTS+=("Fichier .repo existant sauvegardé : ${backup_path}")
    fi

    # Écriture du contenu du dépôt dans le fichier cible
    # Les permissions 644 sont standards pour les fichiers .repo
    cat > "${repo_path}" <<EOF
${REPO_CONTENT}
EOF
    chmod 644 "${repo_path}"
    chown root:root "${repo_path}"

    log_info "Fichier .repo créé avec succès."

    # Post-validation : vérifier que le fichier a bien été écrit
    if [[ ! -f "${repo_path}" ]]; then
        log_error "Le fichier ${repo_path} est introuvable après création. Vérifiez les permissions."
        exit 1
    fi

    # Vérification que le fichier contient bien la section [mon-repo-custom]
    if ! grep -q '^\[' "${repo_path}"; then
        log_error "Le fichier .repo ne contient aucune section valide ([nom-repo])."
        exit 1
    fi

    log_info "Validation du fichier .repo : OK"
    ACTIONS_REALISEES+=("Création du dépôt ${REPO_FILE_NAME} dans ${REPO_DIR} : OK")

    # Nettoyage du cache dnf pour forcer la prise en compte du nouveau dépôt
    log_info "Nettoyage du cache dnf pour intégrer le nouveau dépôt..."
    if dnf clean all >> "${LOG_FILE}" 2>&1; then
        log_info "Cache dnf nettoyé avec succès."
        ACTIONS_REALISEES+=("Nettoyage cache dnf : OK")
    else
        log_warn "Le nettoyage du cache dnf a échoué (non bloquant)."
    fi
}

# =============================================================================
# FONCTION : lancer_dnf_update
# Lance la mise à jour complète du système via 'dnf update'.
# Le flag -y valide automatiquement les confirmations.
# La sortie est loguée pour permettre une analyse post-exécution.
# =============================================================================
lancer_dnf_update() {
    log_info "Lancement de 'dnf update'..."
    log_info "Cette opération peut prendre plusieurs minutes selon le nombre de paquets."

    # Exécution de dnf update avec capture de la sortie dans le log
    # On utilise 'tee' pour afficher ET enregistrer simultanément
    if dnf update -y 2>&1 | tee -a "${LOG_FILE}"; then
        log_info "'dnf update' terminé avec succès."
        ACTIONS_REALISEES+=("dnf update : OK")
    else
        local exit_code=$?
        log_error "'dnf update' a échoué avec le code de sortie ${exit_code}."
        log_error "Consultez le fichier de log pour les détails : ${LOG_FILE}"
        ACTIONS_ECHOUEES+=("dnf update : ÉCHEC (code ${exit_code})")
        exit "${exit_code}"
    fi
}

# =============================================================================
# FONCTION : afficher_rapport
# Affiche un résumé structuré de toutes les actions effectuées, des erreurs
# rencontrées et des avertissements, aussi bien dans la console que dans le log.
# =============================================================================
afficher_rapport() {
    local separator="================================================================="
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo "" | tee -a "${LOG_FILE}"
    echo "${separator}" | tee -a "${LOG_FILE}"
    echo "  RAPPORT D'EXÉCUTION — ${timestamp}" | tee -a "${LOG_FILE}"
    echo "${separator}" | tee -a "${LOG_FILE}"

    # Affichage des actions réussies
    echo "" | tee -a "${LOG_FILE}"
    echo -e "\e[32m✔  ACTIONS RÉALISÉES (${#ACTIONS_REALISEES[@]})\e[0m" | tee -a "${LOG_FILE}"
    if [[ ${#ACTIONS_REALISEES[@]} -gt 0 ]]; then
        for action in "${ACTIONS_REALISEES[@]}"; do
            echo "   → ${action}" | tee -a "${LOG_FILE}"
        done
    else
        echo "   (aucune)" | tee -a "${LOG_FILE}"
    fi

    # Affichage des erreurs rencontrées
    echo "" | tee -a "${LOG_FILE}"
    echo -e "\e[31m✘  ACTIONS ÉCHOUÉES (${#ACTIONS_ECHOUEES[@]})\e[0m" | tee -a "${LOG_FILE}"
    if [[ ${#ACTIONS_ECHOUEES[@]} -gt 0 ]]; then
        for erreur in "${ACTIONS_ECHOUEES[@]}"; do
            echo "   → ${erreur}" | tee -a "${LOG_FILE}"
        done
    else
        echo "   (aucune)" | tee -a "${LOG_FILE}"
    fi

    # Affichage des avertissements et recommandations
    echo "" | tee -a "${LOG_FILE}"
    echo -e "\e[33m⚠  AVERTISSEMENTS / RECOMMANDATIONS (${#AVERTISSEMENTS[@]})\e[0m" | tee -a "${LOG_FILE}"
    if [[ ${#AVERTISSEMENTS[@]} -gt 0 ]]; then
        for avert in "${AVERTISSEMENTS[@]}"; do
            echo "   → ${avert}" | tee -a "${LOG_FILE}"
        done
    else
        echo "   (aucun)" | tee -a "${LOG_FILE}"
    fi

    echo "" | tee -a "${LOG_FILE}"
    echo "  Log complet disponible : ${LOG_FILE}" | tee -a "${LOG_FILE}"
    echo "${separator}" | tee -a "${LOG_FILE}"
    echo "" | tee -a "${LOG_FILE}"
}

# =============================================================================
# POINT D'ENTRÉE PRINCIPAL
# Les fonctions sont appelées dans l'ordre logique d'exécution.
# =============================================================================
main() {
    # Initialisation du fichier de log (création + entête)
    mkdir -p "$(dirname "${LOG_FILE}")"
    echo "=========================================================" >> "${LOG_FILE}"
    echo "  Démarrage du script : $(date '+%Y-%m-%d %H:%M:%S')" >> "${LOG_FILE}"
    echo "  PID : $$  |  Utilisateur : $(whoami)" >> "${LOG_FILE}"
    echo "=========================================================" >> "${LOG_FILE}"

    log_info "Démarrage du script de configuration dépôt CentOS 7"

    verifier_privileges   # Étape 1 : droits root requis
    verifier_os           # Étape 2 : vérification CentOS 7
    installer_dnf         # Étape 3 : dnf doit être présent
    installer_repo        # Étape 4 : ajout du fichier .repo
    lancer_dnf_update     # Étape 5 : mise à jour du système

    afficher_rapport
}

main "$@"
```

---

## Points clés du script

| Zone | Choix technique | Pourquoi |
|---|---|---|
| **Détection OS** | `source /etc/os-release` | Méthode portable et standard (évite de parser `/etc/redhat-release`) |
| **CentOS 7 + dnf** | Installation auto si absent | CentOS 7 livre `yum` par défaut ; `dnf` est disponible mais non préinstallé |
| **Sauvegarde .repo** | Backup horodaté si fichier existant | Permet un rollback manuel sans ré-intervention |
| **Cache dnf** | `dnf clean all` après ajout du repo | Force la découverte du nouveau dépôt à la prochaine requête |
| **Rapport final** | Arrays `ACTIONS_REALISEES` / `ACTIONS_ECHOUEES` | Traçabilité complète, utile pour un audit ou un pipeline CI/CD |
| **Sécurité** | `set -euo pipefail` + `trap EXIT` | Arrêt immédiat en cas d'erreur non gérée, nettoyage garanti des fichiers temporaires |

> **À personnaliser** avant usage : les variables `REPO_FILE_NAME` et `REPO_CONTENT` en tête de script, avec l'URL réelle de votre dépôt et sa clé GPG.

## Utilisateur

vérifie avant que le repository n'a pas été installé avant.  Auteur Philippe Paquis.

## Claude

<details><summary>Réflexion</summary>

The user wants me to add a check before installing the repository to verify it hasn't been installed before, and update the author to Philippe Paquis.

</details>

```bash
#!/usr/bin/env bash
# =============================================================================
# Script       : setup_centos7_repo_and_update.sh
# Description  : Détecte la version de l'OS. Si CentOS 7, vérifie que le
#                dépôt personnalisé n'est pas déjà installé, l'installe si
#                nécessaire, puis lance une mise à jour complète via dnf.
# Auteur       : Philippe Paquis
# Compatible   : CentOS 7
# Usage        : sudo ./setup_centos7_repo_and_update.sh
# =============================================================================

set -euo pipefail
IFS=$'\n\t'

# =============================================================================
# CONFIGURATION — À ADAPTER SELON VOTRE ENVIRONNEMENT
# =============================================================================

# Nom du fichier .repo qui sera créé dans /etc/yum.repos.d/
readonly REPO_FILE_NAME="mon-repo-custom.repo"

# Identifiant unique de la section dans le fichier .repo (la valeur entre [])
# Utilisé pour vérifier si le dépôt est déjà enregistré dans dnf
readonly REPO_ID="mon-repo-custom"

# Chemin de destination des fichiers .repo sur le système
readonly REPO_DIR="/etc/yum.repos.d"

# Contenu du dépôt à créer (remplacez l'URL et les paramètres selon vos besoins)
readonly REPO_CONTENT="[mon-repo-custom]
name=Mon Dépôt Personnalisé - CentOS 7
baseurl=https://example.com/repo/centos/7/x86_64/
enabled=1
gpgcheck=1
gpgkey=https://example.com/repo/RPM-GPG-KEY-custom
metadata_expire=6h"

# Fichier de log pour tracer toutes les actions du script
readonly LOG_FILE="/var/log/setup_centos7_repo.log"

# Fichier temporaire utilisé pour capturer les sorties intermédiaires
TMP_OUTPUT=$(mktemp /tmp/setup_repo_XXXXXX.tmp)

# =============================================================================
# VARIABLES DE SUIVI — Utilisées pour le rapport final
# =============================================================================

ACTIONS_REALISEES=()   # Liste des étapes réussies
ACTIONS_ECHOUEES=()    # Liste des étapes en échec
AVERTISSEMENTS=()      # Recommandations ou points d'attention

# =============================================================================
# FONCTIONS UTILITAIRES
# =============================================================================

# -----------------------------------------------------------------------------
# log_info : Affiche un message d'information horodaté dans la console et
#            dans le fichier de log.
# -----------------------------------------------------------------------------
log_info() {
    local message="$1"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\e[32m[INFO]\e[0m  [${timestamp}] ${message}" | tee -a "${LOG_FILE}"
}

# -----------------------------------------------------------------------------
# log_warn : Affiche un avertissement (non bloquant) et l'enregistre dans
#            le fichier de log.
# -----------------------------------------------------------------------------
log_warn() {
    local message="$1"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\e[33m[WARN]\e[0m  [${timestamp}] ${message}" | tee -a "${LOG_FILE}"
    AVERTISSEMENTS+=("${message}")
}

# -----------------------------------------------------------------------------
# log_error : Affiche une erreur critique dans la console et dans le log.
# -----------------------------------------------------------------------------
log_error() {
    local message="$1"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "\e[31m[ERREUR]\e[0m [${timestamp}] ${message}" | tee -a "${LOG_FILE}"
    ACTIONS_ECHOUEES+=("${message}")
}

# -----------------------------------------------------------------------------
# cleanup : Supprime les fichiers temporaires créés par le script.
#           Appelée automatiquement à la sortie via le trap EXIT.
# -----------------------------------------------------------------------------
cleanup() {
    if [[ -f "${TMP_OUTPUT}" ]]; then
        rm -f "${TMP_OUTPUT}"
    fi
}
trap cleanup EXIT

# =============================================================================
# FONCTION : verifier_privileges
# Vérifie que le script est exécuté avec les droits root, indispensables
# pour installer des paquets et modifier /etc/yum.repos.d/.
# =============================================================================
verifier_privileges() {
    log_info "Vérification des privilèges d'exécution..."

    if [[ "${EUID}" -ne 0 ]]; then
        log_error "Ce script doit être exécuté en tant que root (ou via sudo)."
        exit 1
    fi

    log_info "Privilèges root confirmés."
    ACTIONS_REALISEES+=("Vérification des privilèges root : OK")
}

# =============================================================================
# FONCTION : verifier_os
# Lit /etc/os-release (méthode standard et portable) pour identifier la
# distribution et sa version majeure.
# Retourne proprement si l'OS n'est pas CentOS 7 (sans erreur fatale).
# =============================================================================
verifier_os() {
    log_info "Détection de la distribution et de la version de l'OS..."

    # Vérification de l'existence du fichier de description de l'OS
    if [[ ! -f /etc/os-release ]]; then
        log_error "Fichier /etc/os-release introuvable. Impossible de détecter l'OS."
        exit 1
    fi

    # Chargement des variables de l'OS dans l'environnement courant
    # (ex: ID, VERSION_ID, PRETTY_NAME, etc.)
    # shellcheck source=/dev/null
    source /etc/os-release

    local os_id="${ID:-inconnu}"
    local os_version="${VERSION_ID:-inconnu}"
    # Extraction de la version majeure uniquement (ex: "7.9" → "7")
    local os_version_major
    os_version_major=$(echo "${os_version}" | cut -d'.' -f1)

    log_info "Distribution détectée : ${PRETTY_NAME:-${os_id} ${os_version}}"
    log_info "  → ID        : ${os_id}"
    log_info "  → Version   : ${os_version} (majeure : ${os_version_major})"

    # Vérification stricte : on n'agit que sur CentOS 7
    if [[ "${os_id,,}" != "centos" ]]; then
        log_warn "Distribution non supportée : '${os_id}'. Ce script cible uniquement CentOS 7."
        log_warn "Aucune modification n'a été apportée au système."
        afficher_rapport
        exit 0
    fi

    if [[ "${os_version_major}" != "7" ]]; then
        log_warn "Version CentOS non supportée : '${os_version}'. Ce script cible uniquement CentOS 7."
        log_warn "Aucune modification n'a été apportée au système."
        afficher_rapport
        exit 0
    fi

    log_info "OS validé : CentOS 7 → poursuite du script."
    ACTIONS_REALISEES+=("Détection OS : CentOS ${os_version} confirmé")
}

# =============================================================================
# FONCTION : installer_dnf
# CentOS 7 utilise 'yum' par défaut. Dnf est disponible via les dépôts EPEL
# ou via le paquet 'dnf' directement. On vérifie sa présence et on l'installe
# si nécessaire, car le script a pour objectif de lancer 'dnf update'.
# =============================================================================
installer_dnf() {
    log_info "Vérification de la présence de dnf..."

    if command -v dnf &>/dev/null; then
        local dnf_version
        dnf_version=$(dnf --version 2>/dev/null | head -1)
        log_info "dnf est déjà installé : ${dnf_version}"
        ACTIONS_REALISEES+=("dnf : déjà présent (${dnf_version})")
        return 0
    fi

    log_info "dnf absent — installation via yum..."

    # Pré-condition : yum doit être disponible pour bootstrapper dnf
    if ! command -v yum &>/dev/null; then
        log_error "Ni dnf ni yum ne sont disponibles. Impossible de continuer."
        exit 1
    fi

    # Installation du paquet dnf depuis les dépôts CentOS 7 standards
    if yum install -y dnf >> "${LOG_FILE}" 2>&1; then
        log_info "dnf installé avec succès."
        ACTIONS_REALISEES+=("Installation de dnf via yum : OK")
    else
        log_error "Échec de l'installation de dnf via yum."
        exit 1
    fi

    # Post-validation : s'assurer que dnf est bien fonctionnel
    if ! command -v dnf &>/dev/null; then
        log_error "dnf introuvable après installation. Vérifiez les dépôts yum disponibles."
        exit 1
    fi
}

# =============================================================================
# FONCTION : verifier_repo_existant
# Effectue une double vérification avant toute installation :
#
#   1. Vérification PHYSIQUE : le fichier .repo est-il déjà présent sur disque
#      dans /etc/yum.repos.d/ ?
#
#   2. Vérification LOGIQUE via dnf : le dépôt est-il déjà connu et actif
#      dans la liste des dépôts configurés (même s'il provient d'un fichier
#      différent ou d'un chemin alternatif) ?
#
# Ces deux contrôles combinés évitent une double installation et permettent
# de détecter une configuration fantôme (dépôt enregistré mais fichier absent,
# ou fichier présent mais dépôt désactivé).
#
# Retourne :
#   0 → le dépôt est absent, on peut procéder à l'installation
#   1 → le dépôt est déjà présent (physiquement et/ou logiquement)
# =============================================================================
verifier_repo_existant() {
    local repo_path="${REPO_DIR}/${REPO_FILE_NAME}"
    local fichier_present=false
    local repo_actif=false

    log_info "Vérification préalable : le dépôt '${REPO_ID}' est-il déjà installé ?"

    # ------------------------------------------------------------------
    # CONTRÔLE 1 — Présence physique du fichier .repo sur le disque
    # Un fichier existant ne signifie pas que le dépôt est actif (il peut
    # être désactivé avec enabled=0), mais sa présence indique qu'une
    # installation a déjà eu lieu.
    # ------------------------------------------------------------------
    if [[ -f "${repo_path}" ]]; then
        fichier_present=true
        log_warn "Fichier déjà présent sur le disque : ${repo_path}"

        # Analyse du contenu pour savoir si le dépôt est activé ou non
        if grep -q "^enabled=1" "${repo_path}" 2>/dev/null; then
            log_warn "  → Le dépôt est marqué 'enabled=1' dans le fichier."
        elif grep -q "^enabled=0" "${repo_path}" 2>/dev/null; then
            log_warn "  → Le dépôt est marqué 'enabled=0' (désactivé) dans le fichier."
        else
            log_warn "  → Aucune directive 'enabled' trouvée dans le fichier."
        fi
    fi

    # ------------------------------------------------------------------
    # CONTRÔLE 2 — Présence logique dans le registre dnf
    # 'dnf repolist all' liste tous les dépôts connus par dnf, qu'ils
    # soient activés ou non. On filtre sur le REPO_ID exact pour éviter
    # les faux positifs sur des noms partiellement similaires.
    # ------------------------------------------------------------------
    if dnf repolist all 2>/dev/null | awk '{print $1}' | grep -qx "${REPO_ID}"; then
        repo_actif=true
        log_warn "Dépôt '${REPO_ID}' déjà référencé dans la configuration dnf."
    fi

    # ------------------------------------------------------------------
    # DÉCISION FINALE selon les deux contrôles
    # ------------------------------------------------------------------
    if [[ "${fichier_present}" == true && "${repo_actif}" == true ]]; then
        # Cas nominal d'une installation déjà réalisée : fichier + dépôt actif
        log_warn "━━━ DÉPÔT DÉJÀ INSTALLÉ ━━━"
        log_warn "Le fichier .repo ET le dépôt dnf sont déjà en place."
        log_warn "Aucune réinstallation nécessaire. Passage direct à 'dnf update'."
        AVERTISSEMENTS+=("Dépôt '${REPO_ID}' déjà installé — installation ignorée")
        return 1

    elif [[ "${fichier_present}" == true && "${repo_actif}" == false ]]; then
        # Cas anormal : fichier présent mais non reconnu par dnf
        # (ex: fichier corrompu, section mal formatée, cache dnf obsolète)
        log_warn "━━━ INCOHÉRENCE DÉTECTÉE ━━━"
        log_warn "Le fichier .repo existe mais le dépôt est inconnu de dnf."
        log_warn "Le fichier sera sauvegardé et réinstallé pour corriger l'incohérence."
        AVERTISSEMENTS+=("Fichier .repo présent mais dépôt absent de dnf — réinstallation")
        return 0

    elif [[ "${fichier_present}" == false && "${repo_actif}" == true ]]; then
        # Cas anormal : dépôt actif dans dnf mais sans fichier dans yum.repos.d/
        # (ex: dépôt déclaré dans un fichier de chemin différent ou via rpm)
        log_warn "━━━ INCOHÉRENCE DÉTECTÉE ━━━"
        log_warn "Le dépôt '${REPO_ID}' est actif dans dnf mais sans fichier dans ${REPO_DIR}/."
        log_warn "Vérifiez manuellement l'origine de ce dépôt (rpm -q, autre .repo, etc.)."
        log_warn "Installation du fichier .repo standard malgré tout."
        AVERTISSEMENTS+=("Dépôt '${REPO_ID}' actif dans dnf sans fichier .repo — vérification manuelle recommandée")
        return 0

    else
        # Cas nominal d'une première installation : rien n'existe encore
        log_info "Dépôt '${REPO_ID}' absent (fichier et dnf). Installation requise."
        return 0
    fi
}

# =============================================================================
# FONCTION : installer_repo
# Crée le fichier .repo dans /etc/yum.repos.d/ s'il n'existe pas déjà.
# En cas de réinstallation (fichier existant incohérent), une sauvegarde
# horodatée est réalisée pour permettre un rollback manuel.
# =============================================================================
installer_repo() {
    local repo_path="${REPO_DIR}/${REPO_FILE_NAME}"

    log_info "Installation du dépôt : ${repo_path}"

    # Vérification que le répertoire des dépôts existe
    if [[ ! -d "${REPO_DIR}" ]]; then
        log_error "Répertoire ${REPO_DIR} introuvable. L'installation de yum/rpm semble corrompue."
        exit 1
    fi

    # Si un fichier .repo existe déjà (cas de réinstallation après incohérence
    # détectée par verifier_repo_existant), on sauvegarde avant d'écraser.
    if [[ -f "${repo_path}" ]]; then
        local backup_path="${repo_path}.bak.$(date '+%Y%m%d_%H%M%S')"
        log_warn "Sauvegarde du fichier existant → ${backup_path}"
        cp -p "${repo_path}" "${backup_path}"
        AVERTISSEMENTS+=("Fichier .repo existant sauvegardé : ${backup_path}")
    fi

    # Écriture du contenu du dépôt dans le fichier cible.
    # Permissions 644 et appartenance root:root sont les standards pour
    # les fichiers .repo afin d'éviter toute modification non autorisée.
    cat > "${repo_path}" <<EOF
${REPO_CONTENT}
EOF
    chmod 644 "${repo_path}"
    chown root:root "${repo_path}"

    log_info "Fichier .repo écrit avec succès."

    # Post-validation 1 : vérifier que le fichier a bien été créé sur disque
    if [[ ! -f "${repo_path}" ]]; then
        log_error "Le fichier ${repo_path} est introuvable après création. Vérifiez les permissions."
        exit 1
    fi

    # Post-validation 2 : vérifier qu'une section [repo] est bien présente
    if ! grep -q '^\[' "${repo_path}"; then
        log_error "Le fichier .repo ne contient aucune section valide ([nom-repo])."
        exit 1
    fi

    # Post-validation 3 : vérifier que dnf reconnaît maintenant le dépôt
    log_info "Nettoyage du cache dnf pour intégrer le nouveau dépôt..."
    if ! dnf clean all >> "${LOG_FILE}" 2>&1; then
        log_warn "Le nettoyage du cache dnf a échoué (non bloquant)."
    fi

    if dnf repolist all 2>/dev/null | awk '{print $1}' | grep -qx "${REPO_ID}"; then
        log_info "Dépôt '${REPO_ID}' bien reconnu par dnf après installation."
        ACTIONS_REALISEES+=("Installation du dépôt '${REPO_ID}' (${REPO_FILE_NAME}) : OK")
    else
        log_warn "Le dépôt '${REPO_ID}' n'est pas encore visible dans 'dnf repolist'."
        log_warn "Vérifiez l'URL du dépôt et la connectivité réseau."
        AVERTISSEMENTS+=("Dépôt installé mais non visible dans dnf repolist — vérifier l'URL")
        ACTIONS_REALISEES+=("Création fichier .repo '${REPO_FILE_NAME}' : OK (visibilité dnf à vérifier)")
    fi
}

# =============================================================================
# FONCTION : lancer_dnf_update
# Lance la mise à jour complète du système via 'dnf update'.
# Le flag -y valide automatiquement les confirmations.
# La sortie est loguée pour permettre une analyse post-exécution.
# =============================================================================
lancer_dnf_update() {
    log_info "Lancement de 'dnf update'..."
    log_info "Cette opération peut prendre plusieurs minutes selon le nombre de paquets."

    # Exécution de dnf update avec affichage ET enregistrement simultané dans le log
    if dnf update -y 2>&1 | tee -a "${LOG_FILE}"; then
        log_info "'dnf update' terminé avec succès."
        ACTIONS_REALISEES+=("dnf update : OK")
    else
        local exit_code="${PIPESTATUS[0]}"
        log_error "'dnf update' a échoué avec le code de sortie ${exit_code}."
        log_error "Consultez le fichier de log pour les détails : ${LOG_FILE}"
        ACTIONS_ECHOUEES+=("dnf update : ÉCHEC (code ${exit_code})")
        exit "${exit_code}"
    fi
}

# =============================================================================
# FONCTION : afficher_rapport
# Affiche un résumé structuré de toutes les actions effectuées, des erreurs
# rencontrées et des avertissements, aussi bien dans la console que dans le log.
# =============================================================================
afficher_rapport() {
    local separator="================================================================="
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo "" | tee -a "${LOG_FILE}"
    echo "${separator}" | tee -a "${LOG_FILE}"
    echo "  RAPPORT D'EXÉCUTION — ${timestamp}" | tee -a "${LOG_FILE}"
    echo "  Auteur : Philippe Paquis" | tee -a "${LOG_FILE}"
    echo "${separator}" | tee -a "${LOG_FILE}"

    # Affichage des actions réussies
    echo "" | tee -a "${LOG_FILE}"
    echo -e "\e[32m✔  ACTIONS RÉALISÉES (${#ACTIONS_REALISEES[@]})\e[0m" | tee -a "${LOG_FILE}"
    if [[ ${#ACTIONS_REALISEES[@]} -gt 0 ]]; then
        for action in "${ACTIONS_REALISEES[@]}"; do
            echo "   → ${action}" | tee -a "${LOG_FILE}"
        done
    else
        echo "   (aucune)" | tee -a "${LOG_FILE}"
    fi

    # Affichage des erreurs rencontrées
    echo "" | tee -a "${LOG_FILE}"
    echo -e "\e[31m✘  ACTIONS ÉCHOUÉES (${#ACTIONS_ECHOUEES[@]})\e[0m" | tee -a "${LOG_FILE}"
    if [[ ${#ACTIONS_ECHOUEES[@]} -gt 0 ]]; then
        for erreur in "${ACTIONS_ECHOUEES[@]}"; do
            echo "   → ${erreur}" | tee -a "${LOG_FILE}"
        done
    else
        echo "   (aucune)" | tee -a "${LOG_FILE}"
    fi

    # Affichage des avertissements et recommandations
    echo "" | tee -a "${LOG_FILE}"
    echo -e "\e[33m⚠  AVERTISSEMENTS / RECOMMANDATIONS (${#AVERTISSEMENTS[@]})\e[0m" | tee -a "${LOG_FILE}"
    if [[ ${#AVERTISSEMENTS[@]} -gt 0 ]]; then
        for avert in "${AVERTISSEMENTS[@]}"; do
            echo "   → ${avert}" | tee -a "${LOG_FILE}"
        done
    else
        echo "   (aucun)" | tee -a "${LOG_FILE}"
    fi

    echo "" | tee -a "${LOG_FILE}"
    echo "  Log complet disponible : ${LOG_FILE}" | tee -a "${LOG_FILE}"
    echo "${separator}" | tee -a "${LOG_FILE}"
    echo "" | tee -a "${LOG_FILE}"
}

# =============================================================================
# POINT D'ENTRÉE PRINCIPAL
# =============================================================================
main() {
    # Initialisation du fichier de log (création + entête)
    mkdir -p "$(dirname "${LOG_FILE}")"
    echo "=========================================================" >> "${LOG_FILE}"
    echo "  Démarrage du script : $(date '+%Y-%m-%d %H:%M:%S')"    >> "${LOG_FILE}"
    echo "  Auteur  : Philippe Paquis"                              >> "${LOG_FILE}"
    echo "  PID     : $$  |  Utilisateur : $(whoami)"              >> "${LOG_FILE}"
    echo "=========================================================" >> "${LOG_FILE}"

    log_info "Démarrage du script de configuration dépôt CentOS 7"
    log_info "Auteur : Philippe Paquis"

    verifier_privileges     # Étape 1 : droits root requis

    verifier_os             # Étape 2 : vérification CentOS 7

    installer_dnf           # Étape 3 : dnf doit être présent

    # Étape 4 : vérification de la présence du dépôt avant toute action
    # verifier_repo_existant retourne 1 si le dépôt est déjà correctement
    # installé → on saute l'installation et on passe directement au update
    if verifier_repo_existant; then
        installer_repo      # Étape 4b : installation uniquement si nécessaire
    fi

    lancer_dnf_update       # Étape 5 : mise à jour du système

    afficher_rapport
}

main "$@"
```

---

## Ce qui a changé : la logique de `verifier_repo_existant`

La fonction effectue une **double vérification croisée** avant tout écrasement :

| Fichier `.repo` | Dépôt dans `dnf` | Décision |
|:---:|:---:|---|
| ✅ présent | ✅ actif | **Déjà installé** → installation ignorée, on passe directement au `dnf update` |
| ✅ présent | ❌ absent | **Incohérence** → le fichier est corrompu ou mal formaté, sauvegarde + réinstallation |
| ❌ absent | ✅ actif | **Incohérence** → dépôt enregistré ailleurs (via RPM ou autre `.repo`), avertissement + installation du fichier standard |
| ❌ absent | ❌ absent | **Première installation** → procédure normale |

La vérification logique via `dnf repolist all` est volontairement plus fiable qu'un simple `[[ -f ... ]]`, car un fichier peut exister sur disque sans que son dépôt soit reconnu par dnf (contenu invalide, section `enabled=0`, cache obsolète).
