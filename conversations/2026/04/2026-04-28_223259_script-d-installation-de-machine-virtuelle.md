---
uuid: 533057ab-bbd2-4acb-8013-8e3973e05b58
title: "Script d'installation de machine virtuelle"
date: 2026-04-28
created_at: 2026-04-28T22:32:59.641976+00:00
updated_at: 2026-05-03T22:05:03.353130+00:00
source: claude.ai
---

# Script d'installation de machine virtuelle

## Utilisateur

fais un script pour installer une machine virtuelle sur ce poste

## Claude

<details><summary>Réflexion</summary>

 The user is asking for a VM installation script tailored to AlmaLinux 9 with specific requirements around security, French documentation, and robust error handling. Before I write the script, I need to clarify what type of hypervisor and VM configuration they're targeting, since KVM/QEMU is standard for AlmaLinux but they might prefer something else.

</details>

Avant d'écrire le script, j'ai besoin de quelques précisions pour qu'il corresponde exactement à votre besoin (KVM est natif sur AlmaLinux 9 et recommandé, mais le périmètre peut varier).

_[Appel outil : ask_user_input_v0]_


_[Résultat outil]_
```
{
  "questions": [
    {
      "question": "Quel hyperviseur souhaitez-vous utiliser ?",
      "options": [
        "KVM/libvirt (natif, recommand\u00e9)",
        "VirtualBox",
        "D\u00e9cidez pour moi (KVM)"
      ],
      "type": "single_select"
    },
    {
      "question": "Quelle est la port\u00e9e du script ?",
      "options": [
        "Installer seulement la stack hyperviseur",
        "Stack + cr\u00e9er une 1\u00e8re VM",
        "Stack + VM + d\u00e9marrage auto"
      ],
      "type": "single_select"
    },
    {
      "question": "Si une VM est cr\u00e9\u00e9e, quel OS invit\u00e9 ?",
      "options": [
        "AlmaLinux 9",
        "Debian 12",
        "Ubuntu 24.04",
        "Pas de VM cr\u00e9\u00e9e"
      ],
      "type": "single_select"
    }
  ]
}
```

## Utilisateur

Q : Quel hyperviseur souhaitez-vous utiliser ?
R : 1

Q : Quelle est la portée du script ?
R : Stack + créer une 1ère VM

Q : Si une VM est créée, quel OS invité ?
R : Almalinux 10

## Claude

<details><summary>Réflexion</summary>

 I need to verify that AlmaLinux 10 is actually available and find the correct cloud image URL for the setup.

</details>


_[Appel outil : web_search]_


_[Résultat outil]_
```

```


<details><summary>Réflexion</summary>

 Good, so AlmaLinux 10 is officially out and I've got the cloud image URL. Now I'm ready to write a comprehensive script that sets up the full KVM/libvirt virtualization stack on an AlmaLinux 9 host.

I'm mapping out the complete workflow: validate the environment with pre-flight checks for root access and CPU virtualization support, download and verify the cloud image, configure cloud-init via the cloud-utils package, spin up the VM with virt-install, run validation tests, and generate a final report. I'm building in safety measures like strict bash options, proper error handling with traps, and logging to both file and console. The script will be idempotent where possible—skipping downloads if checksums match and avoiding duplicate VM creation. I'll use the default libvirt NAT network and handle SSH keys either from existing user keys or by generating new ones.

Now I'm thinking through the package dependencies for AlmaLinux 9—I'll need qemu-kvm, libvirt, and related virtualization tools. I'm settling on using `cloud-localds` from EPEL as the cleanest approach, with a fallback to manual ISO creation using `xorriso` if needed.

My installation plan includes the core virtualization tools plus `xorriso` for ISO creation, with optional EPEL for cloud-utils. Now I'm structuring the script with proper error handling and variable setup.

Building out the main functions...

I need to handle the remaining validation and reporting steps, then tie everything together in the main function. For the osinfo variant, I should try detecting AlmaLinux 10 first but gracefully fall back to earlier versions if the osinfo database doesn't recognize it yet. I also need to make sure the script can safely re-run, properly handle SSH key injection from the user's existing key or generate one if needed, manage SELinux contexts on the libvirt image directory, and set up error trapping for cleanup. I'm settling on `--osinfo name=almalinux9` since it's the closest match for AlmaLinux 10 on an EL9 host, and the OS variant mainly affects peripheral defaults like NIC and disk models anyway. For an imported qcow2, virt-install will handle the rest sensibly. I should also prioritize SSH keys over passwords in the script, starting by checking for existing keys in ~/.ssh.

Writing the script... Writing the bash script... Setting up the libvirt image directory and downloading the AlmaLinux cloud image along with its checksum for verification... Setting up logging infrastructure... Setting up error handling and cleanup...

Now I'm defining the initialization function that creates an isolated temporary directory with strict permissions for the cloud-init work, then checking that the script is running with root privileges either directly or through sudo.

Continuing with the OS detection function that validates the system is AlmaLinux 9 or compatible RHEL 9 by reading from the system's OS release file... I'm checking for CPU virtualization support by looking for VMX or SVM flags in the processor info, and if they're missing I'll exit with an error since KVM acceleration won't work without hardware virtualization enabled. Then I'm moving on to verify the KVM kernel module is loaded.

Writing shell script functions... Je vais installer les paquets en bloc d'abord, et si ça échoue partiellement, je vais les installer un par un en tolérant les absents, tout en gardant trace de ce qui manque.

Maintenant je dois configurer libvirt en activant le service libvirtd et en vérifiant qu'il démarre correctement, puis je vais mettre en place le réseau par défaut pour que les VMs aient accès à Internet. Je marque cette étape comme complétée, puis je crée une fonction de validation qui teste la connexion réelle à l'API libvirt en exécutant une commande virsh pour vérifier que le système répond correctement.

Maintenant je définis la fonction de téléchargement d'image qui récupère le fichier qcow2 et son checksum, puis valide l'intégrité avec sha256 en stockant tout directement dans le répertoire libvirt pour préserver le contexte SELinux, avec une vérification d'idempotence pour éviter les téléchargements redondants.

Je télécharge d'abord le fichier CHECKSUM officiel, puis j'extrais la somme SHA256 attendue pour notre image spécifique en parsant le fichier...

Handling alternate checksum formats...

Now I'm checking if the image already exists locally and comparing its SHA256 hash against the expected value to avoid redundant downloads. If the hashes match, I skip the download entirely. If they don't match, I proceed with re-downloading the image. Next comes the actual download step.

Downloading the image file... Finishing the image verification step, then moving on to the disk preparation function which will copy the base image to create an isolated VM disk rather than using a backing file for better production robustness. Finishing up the disk setup with SELinux context restoration if available, then moving on to the cloud-init generation function that will create the user-data and meta-data ISO for VM self-configuration at boot.

Now I'm setting up the cloud-init ISO paths and determining which SSH public key to inject—either from the sudoing user's existing key or by generating a fresh ed25519 key for this VM. Generating SSH key pair...

Now I'm setting up the cloud-config user data file to configure the VM on first boot, disabling password authentication and setting up SSH key access for the guest user with sudo privileges, then enabling automatic security updates.

Configuring SSH hardening...

Now I'm creating the cloud-init ISO seed with the metadata and user data files, checking which ISO generation tool is available on the system. Je vais maintenant implémenter la fonction `create_vm` qui utilise `virt-install` en mode import pour démarrer directement sur le disque cloud sans passer par un installeur, et je dois d'abord vérifier que la VM n'existe pas déjà pour respecter l'idempotence. Finishing the virt-install command with the seed ISO and network configuration, then logging success and moving into the validation phase to check if the VM is properly defined, running, and has received a DHCP address from libvirt.

Now I'm implementing the validation function that checks the VM's existence and state, waits for DHCP assignment with a timeout of up to 90 seconds, and logs the results. Building the shell script... Finishing the output formatting with sections for failed actions and informational messages, then piping everything to a log file...

Now I'm setting up the main orchestration function that coordinates the entire installation process in the correct order: initialization, environment checks, package installation, VM preparation, and testing.

I'm noticing an issue with how the output from `prepare_vm_disk` and `generate_cloud_init` is being captured — since these functions also write log messages to stdout, using `tail -n1` won't reliably get just the path. I should switch to using global variables instead to store the results cleanly, keeping the log output separate from the actual return values.

There's also a potential problem in `generate_cloud_init` where if `target_home` is empty (when there's no SUDO_USER), the path expansion would result in something like `"/.ssh/id_ed25519.pub"` which isn't what I want.

For the logging issue with color codes, I'm thinking the cleanest approach is to check if stderr is a tty before emitting ANSI color codes — since we're piping stdout through `tee`, that's no longer a tty, so I can use that check to conditionally apply colors only for interactive output. I'm debating whether to keep colors in the logs or strip them for cleaner production output — most scripts include them anyway, but removing them entirely would be simpler. The error trap with `${LINENO}` should work fine for reporting, and since I have `set -e`, the script will exit properly after `on_error` runs. I need to check if there's an issue with how the ERR trap interacts with the cleanup trap.

Actually, I should make `on_error` more defensive by disabling the ERR trap inside it so it doesn't fail recursively. For the package installation, I'm concerned that `genisoimage` might not be available on EL9 by default — it could be in CRB or EPEL — so I need to handle the case where the install fails or verify that `xorriso` alone is sufficient.

Looking at the situation, `genisoimage` is deprecated in favor of `xorriso` anyway, so I'll drop it from the required packages and rely on `xorriso` for NoCloud ISO generation. The fallback logic in `generate_cloud_init` already handles either tool, so this simplifies things. I'm setting up the package list with just the core tools that should all be available in EL9's default repos.

For the CPU passthrough, `host-passthrough` with `q35` is ideal but requires nested virtualization if running on a VM — since the user mentioned "ce poste" implying bare metal, I'll keep it but consider switching to `host-model` for better compatibility.

Now I'm working through the `--osinfo` syntax for virt-install. The modern approach is to use `detect=on,name=almalinux9,require=off` which attempts to detect the OS from the disk, falls back to almalinux9 if detection fails, and doesn't error out if everything fails. This is the safest approach.

For SELinux, the default context in `/var/lib/libvirt/images` should work fine as long as I call `restorecon` after placing files there. On the disk setup, I'm copying the base qcow2 image and resizing it — since `qemu-img resize` only changes virtual size on qcow2 files, the actual file size stays efficient. AlmaLinux cloud images come with growpart built in, so the filesystem should expand automatically.

I'm realizing the trap logic works correctly: on normal exit, the EXIT trap runs cleanup but the ERR trap doesn't fire. The hostname FQDN with `manage_etc_hosts: true` handles itself fine. Now I'm cleaning up the script — removing color codes for cleaner logs, switching to global variables instead of stdout for return values, trimming the package list, and adding a brief explanatory header. One edge case: if the user runs this without internet, the download from repo.almalinux.org will fail and the script exits with an error, which is acceptable. The user in Bordeaux might see slower downloads but it should still work.

I'm adding an SSH connection hint to the final report. One thing I'm reconsidering: in the validate_vm function, `virsh domifaddr` pulls IPs from libvirt's DHCP server, and the lease assignment happens early in the boot process — well before cloud-init finishes. So even with `package_upgrade: true` potentially extending boot time, the IP should appear within 30-60 seconds, giving us plenty of headroom with the 90-second timeout. This script is getting substantial enough that it definitely needs to be output as a file artifact.

I'm also thinking about whether to add the user to the libvirt group for later unprivileged VM management. Since the script runs as root, it's not strictly necessary for execution, but I'll include logic to add SUDO_USER to the libvirt group if that variable is set. I'll place this in the configure_libvirt function.

Adding safeguards for bash compatibility...

Now I'm ready to write out the complete script. I'll do a syntax check with bash -n first before moving it to the outputs directory. Since the network is disabled in this environment, I can't actually test virt-install, but the syntax validation will catch any issues. This is a fairly substantial script at over 200 lines, so I want to make sure it's solid before finalizing.

</details>

Parfait — AlmaLinux 10 est bien disponible (image cloud officielle confirmée à `https://repo.almalinux.org/almalinux/10/cloud/x86_64/images/`). Je vais générer un script qui :

- vérifie les pré-requis (root, OS EL9, VT-x/AMD-V),
- installe la stack **KVM/QEMU + libvirt + virt-install + xorriso**,
- active `libvirtd` et le réseau NAT `default`,
- télécharge l'image cloud AlmaLinux 10 + **vérification SHA256**,
- prépare un disque qcow2 dédié à la VM (copie + resize),
- génère un **ISO cloud-init NoCloud** (utilisateur `almalinux`, clé SSH injectée, durcissement SSH),
- crée la VM en mode `--import`,
- teste l'état + récupère l'IP DHCP,
- produit un **rapport final**.

Je crée le fichier puis je vérifie sa syntaxe avant de vous le livrer.

_[Appel outil : create_file]_


_[Résultat outil]_
```
File created successfully: /home/claude/install_vm_kvm.sh
```


<details><summary>Réflexion</summary>

 I'm going to validate the script syntax using bash's built-in check, and run shellcheck to catch any potential issues.

</details>

Je vérifie la syntaxe et la cohérence du script avant livraison :

_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"SYNTAX_OK\n666 /home/claude/install_vm_kvm.sh\n","stderr":""}
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"shellcheck indisponible — analyse syntaxique bash -n suffisante\n","stderr":""}
```


_[Appel outil : bash_tool]_


_[Résultat outil]_
```
{"returncode":0,"stdout":"-rw-r--r-- 1 claude root 26448 Apr 28 22:41 /mnt/user-data/outputs/install_vm_kvm.sh\n","stderr":""}
```


_[Appel outil : present_files]_


_[Résultat outil]_
```

```

Script livré (666 lignes, syntaxe vérifiée). Voici en résumé ce qu'il fait et comment l'utiliser.

## Utilisation

```bash
chmod +x install_vm_kvm.sh
sudo ./install_vm_kvm.sh
# ou avec paramètres surchargés :
sudo VM_NAME=web01 VM_RAM=4096 VM_VCPUS=4 VM_DISK_SIZE=40 ./install_vm_kvm.sh
```

## Architecture du script

**11 sections, 13 fonctions** organisées en pipeline défensif :

1. **Pré-conditions** (`check_root`, `check_os`, `check_virtualization`) — on échoue vite si le terrain n'est pas propice (pas root, pas EL9, pas de VT-x/AMD-V).
2. **Stack hyperviseur** (`install_packages`, `configure_libvirt`, `validate_libvirt`) — installation idempotente avec fallback paquet-par-paquet en cas d'échec groupé, démarrage du réseau NAT `default`, ajout du `SUDO_USER` au groupe `libvirt`.
3. **Image cloud** (`download_image`) — récupération du `CHECKSUM` officiel + vérification SHA256 obligatoire ; si l'image existe déjà avec une bonne somme, on saute le téléchargement.
4. **Disque VM** (`prepare_vm_disk`) — copie (avec reflink CoW si XFS/Btrfs) plutôt que backing file, pour que la VM soit autonome ; redimensionnement à la taille demandée.
5. **Cloud-init** (`generate_cloud_init`) — génération de `user-data` + `meta-data` + ISO `cidata` via `xorriso`. Compte `almalinux`, mot de passe verrouillé (`lock_passwd: true`), clé SSH récupérée depuis `~/.ssh/id_*.pub` ou générée automatiquement, **durcissement SSH** (drop-in `99-hardening.conf`), `package_upgrade` au premier boot.
6. **Création VM** (`create_vm`) — `virt-install --import` avec machine `q35`, CPU `host-passthrough`, virtio disk + NIC.
7. **Validation post-déploiement** (`validate_vm`) — `virsh domstate` + attente du bail DHCP via `virsh domifaddr` (jusqu'à 90 s).
8. **Rapport final** (`write_report`) — synthèse `OK / KO / INFOS` dans `/var/log/install_vm_kvm/report_<timestamp>.txt`.

## Points de robustesse

- `set -euo pipefail` + `IFS=$'\n\t'` dès le début.
- `trap ERR` qui capture la **ligne fautive** et écrit un rapport `ÉCHEC`.
- `trap EXIT` pour nettoyer le `mktemp -d` (avec `chmod 700`) systématiquement.
- Tous les logs `tee`-és vers `/var/log/install_vm_kvm/install_<timestamp>.log`.
- Permissions + `restorecon` appliqués à tous les fichiers déposés sous `/var/lib/libvirt/images` (contexte SELinux `virt_image_t`).
- **Idempotence** : VM existante → skip ; image conforme → skip ; service déjà actif → skip.

## Après exécution

Le rapport vous donne directement la commande de connexion : `ssh almalinux@<IP>` (la clé privée correspondante est soit la vôtre, soit `/var/lib/libvirt/images/<VM_NAME>_id_ed25519` si le script a dû en générer une). En console : `virsh console <VM_NAME>` (sortie avec `Ctrl+]`).

## Utilisateur

où trouver les paramètres de connexion à la VM ?

## Claude

Plusieurs endroits, dans l'ordre du plus pratique au plus brut :

## 1. Le rapport généré par le script (le plus simple)

À la fin de l'exécution, le script affiche un bloc « RAPPORT » à l'écran ET l'archive dans :

```
/var/log/install_vm_kvm/report_<TIMESTAMP>.txt
```

Dans la section `INFOS / RECOMMANDATIONS` vous trouvez directement :

```
[..] Connexion : ssh almalinux@192.168.122.X
[..] Console série : virsh console alma10-vm01 (Ctrl+] pour quitter)
```

Pour le relire à tout moment :

```bash
sudo ls -lt /var/log/install_vm_kvm/report_*.txt | head -1
sudo cat /var/log/install_vm_kvm/report_<TIMESTAMP>.txt
```

## 2. Récupérer l'IP a posteriori

L'IP est attribuée par DHCP par le réseau libvirt `default`, donc elle peut **changer** entre deux démarrages. Pour la retrouver :

```bash
sudo virsh domifaddr alma10-vm01
```

Sortie typique :
```
 Name       MAC address          Protocol     Address
-------------------------------------------------------------------------------
 vnet0      52:54:00:ab:cd:ef    ipv4         192.168.122.42/24
```

Si `domifaddr` ne renvoie rien (la VM n'a pas encore renouvelé son bail), deux alternatives :

```bash
# Vu côté hyperviseur (baux DHCP de dnsmasq libvirt)
sudo virsh net-dhcp-leases default

# Ou sniff ARP sur le bridge libvirt
sudo arp -an | grep virbr0
```

## 3. Les identifiants de la VM

| Élément | Valeur |
|---|---|
| **Utilisateur** | `almalinux` |
| **Mot de passe** | aucun — verrouillé volontairement (`lock_passwd: true`) |
| **Authentification** | clé SSH uniquement |
| **Sudo** | `NOPASSWD` pour `almalinux` |
| **Login root SSH** | désactivé (durcissement) |

## 4. Quelle clé SSH a été utilisée ?

Le script a essayé dans cet ordre :

1. `~/.ssh/id_ed25519.pub` puis `~/.ssh/id_rsa.pub` de l'utilisateur ayant lancé `sudo`
2. `/root/.ssh/id_ed25519.pub` puis `/root/.ssh/id_rsa.pub`
3. Sinon, **génération automatique** d'une paire dédiée :
   ```
   /var/lib/libvirt/images/alma10-vm01_id_ed25519       (clé privée)
   /var/lib/libvirt/images/alma10-vm01_id_ed25519.pub   (clé publique)
   ```

Le log indique laquelle a été retenue :

```bash
sudo grep "Clé SSH" /var/log/install_vm_kvm/install_*.log
```

Si une paire a été générée, connectez-vous avec :

```bash
sudo ssh -i /var/lib/libvirt/images/alma10-vm01_id_ed25519 almalinux@<IP>
```

## 5. Plan B — la console série (toujours disponible)

Pas besoin du réseau, ça marche même si la VM n'a pas d'IP :

```bash
sudo virsh console alma10-vm01
# Sortie : Ctrl + ]
```

Au premier boot, attendez la fin de cloud-init (le `package_upgrade` peut prendre 1-2 min) avant que SSH soit réellement opérationnel. Pour suivre :

```bash
sudo virsh console alma10-vm01
# puis dans la VM :
sudo cloud-init status --wait
```

## Récap minimal

```bash
# 1. IP
sudo virsh domifaddr alma10-vm01

# 2. Connexion (clé courante)
ssh almalinux@<IP>

# 3. Si clé générée par le script
sudo ssh -i /var/lib/libvirt/images/alma10-vm01_id_ed25519 almalinux@<IP>

# 4. Secours sans réseau
sudo virsh console alma10-vm01
```
