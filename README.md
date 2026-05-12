# Conversations Archive

Dépôt d'archivage de conversations exportées en Markdown.

## Structure

```
conversations/AAAA/MM/   Conversations classées chronologiquement
metadata/                Métadonnées éventuelles (JSON/YAML)
scripts/
  ├── import-conversations.sh   Import depuis un dossier source
  └── generate-index.sh         Régénération de INDEX.md
docs/                    Documentation interne
INDEX.md                 Table des matières (régénérée automatiquement)
```

## Utilisation

### Importer des conversations depuis un dossier source
```bash
./scripts/import-conversations.sh /chemin/vers/dossier-source
```

L'import :
- détecte la date (front-matter YAML, nom de fichier, sinon mtime),
- classe dans `conversations/AAAA/MM/`,
- normalise le nom : `AAAA-MM-JJ_HHMMSS_slug.md`,
- évite les doublons (checksum SHA-256),
- régénère automatiquement INDEX.md.

### Régénérer l'index manuellement
```bash
./scripts/generate-index.sh
```

## Hook pre-commit

Un hook valide chaque fichier Markdown avant commit :
- encodage UTF-8 valide,
- fichier terminé par un newline,
- taille raisonnable (< 5 Mo),
- (optionnel) `markdownlint` si installé.

## Convention de nommage

`AAAA-MM-JJ_HHMMSS_slug-en-minuscules.md`

Initialisé le 2026-05-12.
