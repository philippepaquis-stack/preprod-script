#!/usr/bin/env bash
# =============================================================================
# import-conversations.sh
# Importe des fichiers Markdown depuis un dossier source dans le dépôt.
#   - détecte la date (front-matter YAML, nom de fichier, sinon mtime)
#   - range dans conversations/AAAA/MM/
#   - normalise le nom : AAAA-MM-JJ_HHMMSS_slug.md
#   - évite les doublons (SHA-256)
#   - régénère INDEX.md à la fin
# Usage : ./scripts/import-conversations.sh <dossier_source>
# =============================================================================
set -euo pipefail

SOURCE="${1:-}"
if [[ -z "${SOURCE}" || ! -d "${SOURCE}" ]]; then
    echo "Usage : $0 <dossier_source>" >&2
    exit 1
fi

# On exige d'être dans un dépôt git, et on travaille à sa racine.
REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [[ -z "${REPO_ROOT}" ]]; then
    echo "Erreur : non lancé depuis un dépôt Git." >&2
    exit 1
fi
cd "${REPO_ROOT}"

imported=0; skipped=0; errors=0

# Slugify : translittération ASCII puis simplification.
slugify() {
    echo "$1" \
        | iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null \
        | tr '[:upper:]' '[:lower:]' \
        | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//' \
        | cut -c1-60
}

# Index des checksums déjà présents (pour la déduplication).
declare -A existing_sums
while IFS= read -r -d '' f; do
    sum=$(sha256sum "${f}" | awk '{print $1}')
    existing_sums["${sum}"]="${f}"
done < <(find conversations -type f -name '*.md' -print0 2>/dev/null)

# Boucle d'import. -print0 / read -d '' = robuste aux espaces/sauts de ligne.
while IFS= read -r -d '' src; do
    base=$(basename "${src}")
    [[ "${base}" != *.md ]] && continue

    sum=$(sha256sum "${src}" | awk '{print $1}')
    if [[ -n "${existing_sums[${sum}]:-}" ]]; then
        echo "[SKIP] doublon (déjà : ${existing_sums[${sum}]}) : ${src}"
        skipped=$((skipped + 1))
        continue
    fi

    # 1) Date depuis front-matter YAML (les 20 premières lignes).
    date_str=""
    if head -n 20 "${src}" | grep -qE '^date:[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}'; then
        date_str=$(head -n 20 "${src}" \
            | grep -E '^date:' | head -n1 \
            | sed -E 's/^date:[[:space:]]*//; s/T.*//; s/[[:space:]].*//')
    fi
    # 2) Sinon, date dans le nom de fichier.
    if [[ -z "${date_str}" ]] && [[ "${base}" =~ ([0-9]{4}-[0-9]{2}-[0-9]{2}) ]]; then
        date_str="${BASH_REMATCH[1]}"
    fi
    # 3) Sinon, mtime du fichier.
    if [[ -z "${date_str}" ]]; then
        date_str=$(date -r "${src}" +%Y-%m-%d)
    fi
    time_str=$(date -r "${src}" +%H%M%S)

    year="${date_str%%-*}"
    month=$(echo "${date_str}" | cut -d- -f2)

    if [[ ! "${year}" =~ ^[0-9]{4}$ ]] || [[ ! "${month}" =~ ^[0-9]{2}$ ]]; then
        echo "[ERR ] date invalide pour ${src} : ${date_str}" >&2
        errors=$((errors + 1))
        continue
    fi

    # Titre = premier H1 si présent, sinon nom de fichier.
    title=$(grep -m1 -E '^#[[:space:]]' "${src}" 2>/dev/null | sed -E 's/^#[[:space:]]+//' || true)
    [[ -z "${title}" ]] && title="${base%.md}"
    slug=$(slugify "${title}")
    [[ -z "${slug}" ]] && slug="sans-titre"

    target_dir="conversations/${year}/${month}"
    mkdir -p "${target_dir}"
    target_file="${target_dir}/${date_str}_${time_str}_${slug}.md"

    # Si la cible existe déjà (autre fichier, même nom), on suffixe.
    if [[ -e "${target_file}" ]]; then
        i=1
        while [[ -e "${target_dir}/${date_str}_${time_str}_${slug}-${i}.md" ]]; do
            i=$((i + 1))
        done
        target_file="${target_dir}/${date_str}_${time_str}_${slug}-${i}.md"
    fi

    cp -p "${src}" "${target_file}"

    # Garantir un newline final (sinon le hook pre-commit refusera le commit).
    if [[ "$(tail -c 1 "${target_file}" | wc -l)" -eq 0 ]]; then
        echo "" >> "${target_file}"
    fi

    echo "[OK  ] ${src} -> ${target_file}"
    imported=$((imported + 1))
    existing_sums["${sum}"]="${target_file}"
done < <(find "${SOURCE}" -type f -name '*.md' -print0)

echo ""
echo "Résultat : ${imported} importé(s), ${skipped} ignoré(s), ${errors} erreur(s)."

if (( imported > 0 )) && [[ -x scripts/generate-index.sh ]]; then
    echo "Régénération de l'index…"
    ./scripts/generate-index.sh
fi
exit 0
