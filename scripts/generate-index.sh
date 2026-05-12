#!/usr/bin/env bash
# =============================================================================
# generate-index.sh
# Parcourt conversations/AAAA/MM/ et écrit INDEX.md à la racine.
# Le titre est extrait du premier H1 ; à défaut, du nom de fichier.
# =============================================================================
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [[ -z "${REPO_ROOT}" ]]; then
    echo "Erreur : non lancé depuis un dépôt Git." >&2
    exit 1
fi
cd "${REPO_ROOT}"

OUT="INDEX.md"
# Écriture atomique : on génère dans un tmp puis on déplace, pour ne jamais
# laisser un INDEX.md tronqué en cas d'interruption.
TMP=$(mktemp)
trap 'rm -f "${TMP}"' EXIT

{
    echo "# Index des conversations"
    echo ""
    echo "_Généré automatiquement le $(date '+%Y-%m-%d %H:%M:%S')_"
    echo ""

    if ! find conversations -type f -name '*.md' 2>/dev/null | grep -q .; then
        echo "_Aucune conversation pour l'instant._"
    else
        prev_year=""
        prev_month=""
        # sort -r = ordre décroissant => plus récent en haut.
        while IFS= read -r f; do
            year=$(echo "${f}" | awk -F/ '{print $2}')
            month=$(echo "${f}" | awk -F/ '{print $3}')

            if [[ "${year}" != "${prev_year}" ]]; then
                echo ""
                echo "## ${year}"
                prev_year="${year}"
                prev_month=""
            fi
            if [[ "${month}" != "${prev_month}" ]]; then
                case "${month}" in
                    01) m_name="Janvier" ;;   02) m_name="Février" ;;
                    03) m_name="Mars" ;;      04) m_name="Avril" ;;
                    05) m_name="Mai" ;;       06) m_name="Juin" ;;
                    07) m_name="Juillet" ;;   08) m_name="Août" ;;
                    09) m_name="Septembre" ;; 10) m_name="Octobre" ;;
                    11) m_name="Novembre" ;;  12) m_name="Décembre" ;;
                    *)  m_name="${month}" ;;
                esac
                echo ""
                echo "### ${m_name}"
                echo ""
                prev_month="${month}"
            fi

            title=$(grep -m1 -E '^#[[:space:]]' "${f}" 2>/dev/null | sed -E 's/^#[[:space:]]+//' || true)
            [[ -z "${title}" ]] && title=$(basename "${f}" .md)
            echo "- [${title}](${f})"
        done < <(find conversations -type f -name '*.md' | sort -r)
    fi
} > "${TMP}"

mv "${TMP}" "${OUT}"
echo "Index régénéré : ${OUT}"
