---
uuid: f44733c9-6043-4cf8-9157-a2d02330fd20
title: "Script de configuration Puppet sur AlmaLinux 10"
date: 2026-04-28
created_at: 2026-04-28T22:20:44.609181+00:00
updated_at: 2026-05-06T23:31:33.649540+00:00
source: claude.ai
---

# Script de configuration Puppet sur AlmaLinux 10

## Utilisateur

prépare un script pour configurer pupet sur almalinux 10. Il servira à installer cette machine, à la maintenir les fichiers de conf et à installer des logiciels

## Claude

<details><summary>Réflexion</summary>

The user wants a Puppet configuration script for AlmaLinux 10. Note: their preferences mention AlmaLinux 9, but they're asking for AlmaLinux 10. I'll target AlmaLinux 10 (which is based on RHEL 10).

Let me create a comprehensive bash script that:
1. Installs Puppet agent on AlmaLinux 10
2. Configures it
3. Sets up maintenance capabilities
4. Follows all the user's coding standards

Key considerations for AlmaLinux 10:
- AlmaLinux 10 is based on RHEL 10 (el10)
- Puppet 8 is the current version


- The Puppet repository for el10 needs verification

I'll structure this with modular functions for each major task, French comments throughout, validation checks before and after each step, comprehensive error handling with rollback capabilities, and a final summary report. The script will handle prerequisites validation, repository setup, agent installation, puppet.conf configuration with server details and runtime settings, service management, initial agent testing, and detailed reporting.

Writing the installation script...

</details>


_[Appel outil : view]_


_[Résultat outil]_
```
3.9M	/mnt/skills/public
1.2M	/mnt/skills/public/docx
155K	/mnt/skills/public/docx.skill
1.5K	/mnt/skills/public/docx/LICENSE.txt
20K	/mnt/skills/public/docx/SKILL.md
1.1M	/mnt/skills/public/docx/scripts
15K	/mnt/skills/public/file-reading
5.5K	/mnt/skills/public/file-reading.skill
1.5K	/mnt/skills/public/file-reading/LICENSE.txt
13K	/mnt/skills/public/file-reading/SKILL.md
15K	/mnt/skills/public/frontend-design
6.0K	/mnt/skills/public/frontend-design.skill
10K	/mnt/skills/public/frontend-design/LICENSE.txt
4.5K	/mnt/skills/public/frontend-design/SKILL.md
61K	/mnt/skills/public/pdf
19K	/mnt/skills/public/pdf-reading
8.0K	/mnt/skills/public/pdf-reading.skill
1.5K	/mnt/skills/public/pdf-reading/LICENSE.txt
5.5K	/mnt/skills/public/pdf-reading/REFERENCE.md
11K	/mnt/skills/public/pdf-reading/SKILL.md
22K	/mnt/skills/public/pdf.skill
12K	/mnt/skills/public/pdf/FORMS.md
1.5K	/mnt/skills/public/pdf/LICENSE.txt
17K	/mnt/skills/public/pdf/REFERENCE.md
8.0K	/mnt/skills/public/pdf/SKILL.md
23K	/mnt/skills/public/pdf/scripts
1.2M	/mnt/skills/public/pptx
161K	/mnt/skills/public/pptx.skill
1.5K	/mnt/skills/public/pptx/LICENSE.txt
11K	/mnt/skills/public/pptx/SKILL.md
7.0K	/mnt/skills/public/pptx/editing.md
15K	/mnt/skills/public/pptx/pptxgenjs.md
1.1M	/mnt/skills/public/pptx/scripts
3.5K	/mnt/skills/public/product-self-knowledge
1.5K	/mnt/skills/public/product-self-knowledge.skill
3.0K	/mnt/skills/public/product-self-knowledge/SKILL.md
1.1M	/mnt/skills/public/xlsx
148K	/mnt/skills/public/xlsx.skill
1.5K	/mnt/skills/public/xlsx/LICENSE.txt
12K	/mnt/skills/public/xlsx/SKILL.md
1.1M	/mnt/skills/public/xlsx/scripts

```


<details><summary>Réflexion</summary>

No specific script skill needed here. Let me write the Puppet setup script directly.

</details>


_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /mnt/user-data/outputs/setup_puppet_almalinux10.sh
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Voici le script complet. Voici ce qu'il fait et comment l'utiliser :

---

## Utilisation

```bash
# Usage minimal (--server est obligatoire)
sudo bash setup_puppet_almalinux10.sh --server puppet.example.com

# Usage complet
sudo bash setup_puppet_almalinux10.sh \
  --server puppet.example.com \
  --certname monserveur.example.com \
  --env staging \
  --interval 3600 \
  --dry-run
```

---

## Ce que fait le script (10 étapes)

| Étape | Action |
|-------|--------|
| 0 | Vérifications préalables : root, OS AlmaLinux 10, port 8140 accessible, DNS |
| 1 | Initialisation du log structuré (`/var/log/puppet_setup.log`) |
| 2 | Ajout du dépôt Puppet 8 officiel (`el10`) |
| 3 | Installation de `puppet-agent` via `dnf` |
| 4 | Écriture de `puppet.conf` (server, certname, env, runinterval, SSL) |
| 5 | Vérification/conseil firewalld pour le port 8140 sortant |
| 6 | Activation et démarrage du service `puppet` (systemd) |
| 7 | Premier run en mode `--noop` pour déclencher la CSR |
| 8 | Configuration Hiera de base (hiérarchie nodes/roles/env/common) |
| 9 | Section cron commentée (alternative au mode service) |
| 10 | Validation finale + rapport complet |

---

## Après le script : signer le certificat côté serveur

```bash
# Sur le Puppet Master
puppetserver ca sign --certname monserveur.example.com

# Sur le nœud : déclencher un run réel
puppet agent --test
```

## Utilisateur

prépare un script pour installer et configurer un serveur pupet sur almalinux 10. Il servira à installer des machines, à la maintenir les fichiers de conf et à installer des logiciels

## Claude

<details><summary>Réflexion</summary>

The user wants a script to install and configure a Puppet Server (master) on AlmaLinux 10. This is different from the previous script which was for the Puppet Agent. This is for the server side.

Let me create a comprehensive script that:
1. Installs Puppet Server (puppetserver)
2. Configures it properly
3. Sets up PuppetDB (optional but recommended)
4. Configures Hiera
5. Sets up r10k for code management
6. Configures the CA
7. Sets up firewall rules
8. Validates everything


Now I'm writing the script following the established pattern with French comments, helper functions, validation checks, and a final report, but adapted for AlmaLinux 10 compatibility.

</details>


_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /mnt/user-data/outputs/setup_puppet_server_almalinux10.sh
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Voici le script complet pour le **Puppet Server**. Voici la vue d'ensemble :

---

## Utilisation

```bash
# Minimal (les deux arguments sont obligatoires)
sudo bash setup_puppet_server_almalinux10.sh \
  --hostname puppet.example.com \
  --db-password "MonMotDePasse!42"

# Complet avec Git et tuning JVM
sudo bash setup_puppet_server_almalinux10.sh \
  --hostname puppet.example.com \
  --db-password "MonMotDePasse!42" \
  --r10k-remote "https://github.com/monorg/control-repo.git" \
  --java-heap 4g \
  --dns-alt "puppet,puppet.lan,puppet.internal" \
  --dry-run
```

---

## Ce que le script installe et configure (13 étapes)

| Étape | Action |
|-------|--------|
| 0 | Prérequis : root, OS, RAM (≥4 Go), disque (≥10 Go), DNS, Internet |
| 1 | Hostname système → FQDN Puppet + /etc/hosts |
| 2 | `dnf update` + outils + synchronisation NTP (chrony) |
| 3 | Dépôt Puppet 8 + `puppetserver` + `puppetdb` + PostgreSQL 16 |
| 4 | PostgreSQL : rôle `puppetdb`, base, `pg_trgm`, `pg_hba.conf` |
| 5 | Heap JVM (`/etc/sysconfig/puppetserver`) |
| 6 | `puppet.conf` (server, certname, storeconfigs → PuppetDB) |
| 7 | **Hiera 5** : 7 niveaux (nœud → rôle → profil → datacenter → OS → env → common) |
| 8 | Structure `production/` : `manifests/`, `site-modules/`, `data/`, `site.pp`, profils de base |
| 9 | **r10k** : installé + `r10k.yaml`, prêt pour le déploiement Git |
| 10 | Démarrage `puppetserver` + attente port 8140 |
| 11 | Démarrage `puppetdb` + connexion PostgreSQL + terminus |
| 12 | `firewalld` : ouverture ports 8140 et 8081 |
| 13 | Validation complète (services, CA, ports, run test) |

---

## Après le script : connecter les agents

```bash
# Sur chaque agent
sudo bash setup_puppet_agent.sh --server puppet.example.com

# Sur le serveur : signer les certificats
puppetserver ca list
puppetserver ca sign --all

# Déployer le code depuis Git
r10k deploy environment -pv
```
