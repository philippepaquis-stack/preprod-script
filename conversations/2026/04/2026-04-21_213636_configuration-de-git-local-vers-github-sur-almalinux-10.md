---
uuid: 4bcbfaf0-e645-40ab-9c4d-38481218b50e
title: "Configuration de Git local vers GitHub sur AlmaLinux 10"
date: 2026-04-21
created_at: 2026-04-21T21:36:36.659145+00:00
updated_at: 2026-04-21T21:38:46.492645+00:00
source: claude.ai
---

# Configuration de Git local vers GitHub sur AlmaLinux 10

## Utilisateur

écris une procédure pour almalinux 10 pour configurer Git local vers GitHub

## Claude

<details><summary>Réflexion</summary>

The user wants a procedure for AlmaLinux 10 to configure Git locally towards GitHub. Let me write a comprehensive bash script following their preferences.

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

The user wants a procedure for AlmaLinux 10 (note: they said AlmaLinux 10, not AlmaLinux 9 from their preferences - but the preferences say AlmaLinux 9 compatible. The user explicitly asked for AlmaLinux 10, so I'll write for AlmaLinux 10) to configure Git locally towards GitHub.

Let me write a comprehensive bash script following their preferences (AlmaLinux 9 compatible scripts, but targeting AlmaLinux 10 as requested). The script should:
1. Install Git
2. Configure Git (name, email, default branch, etc.)


3. Set up SSH key for GitHub
4. Configure credential helper
5. Validate everything

I'll also create a nice diagram showing the workflow, then write the script with all the requirements from user preferences.

</details>

Voici la procédure complète — d'abord un aperçu du flux, puis le script de configuration.

_[Appel outil : visualize:show_widget]_


_[Résultat outil]_
```
Content rendered and shown to the user. Please do not duplicate the shown content in text because it's already visually represented.
[This tool call rendered an interactive widget in the chat. The user can already see the result — do not repeat it in text or with another visualization tool.]
```


<details><summary>Réflexion</summary>

Now let me write the comprehensive bash script for configuring Git towards GitHub on AlmaLinux 10.

</details>

Voici maintenant le script complet :

_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /mnt/user-data/outputs/configure_git_github.sh
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Le script est prêt. Voici ce qu'il fait dans l'ordre :

**7 étapes enchaînées**, toutes avec validation et rapport final :

1. **Pré-conditions** — vérifie que l'on n'est pas root, que `sudo` est disponible, que github.com est joignable
2. **Installation Git** — via `dnf5` (AlmaLinux 10) ou `dnf` en fallback, avec détection de version existante
3. **Identité Git** — nom, email, branche par défaut (`main`), éditeur, `pull.rebase`, `push.default`, activation de `libsecret` ou fallback cache
4. **Clé SSH ED25519** — génération avec sauvegarde automatique de l'ancienne clé, permissions 600/644 vérifiées
5. **ssh-agent + `~/.ssh/config`** — bloc GitHub propre avec `IdentitiesOnly yes`, `ServerAliveInterval`, `AddKeysToAgent`
6. **Instructions clé publique** — affichage + copie auto dans le presse-papier si `wl-copy` (Wayland) ou `xclip` est disponible
7. **Tests** — `ssh -T git@github.com` + clone de test avec timeout, puis rapport coloré

**Usage rapide :**
```bash
chmod +x configure_git_github.sh

# Mode interactif (recommandé)
bash configure_git_github.sh

# Mode non-interactif (CI / provisioning)
bash configure_git_github.sh --name "Jean Dupont" --email jean@exemple.com
```

**Point important AlmaLinux 10 :** le script détecte automatiquement `dnf5` (gestionnaire par défaut sur AL10) et bascule sur `dnf` si absent, ce qui le rend compatible AL9 aussi.
