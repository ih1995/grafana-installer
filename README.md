# Grafana Installer

## Overview
**Grafana Installer v1.0.1** is a fully automated Bash script designed to install and configure the latest stable version of **Grafana OSS** on **Ubuntu 22.04 (Jammy Jellyfish)** systems. It uses the official Debian repository, ensures all dependencies are properly installed, and automatically resets the default admin password.

Project is modularized—integrating helper submodules such as [`check-root-privilege`](https://gitlab.homayouni.info/homayouni/check-root-privilege) and [`find-os-version`](https://gitlab.homayouni.info/homayouni/find-os-version)—to guarantee a consistent, validated, and secure installation process.

---

## Features
- Verified root privilege detection before installation.
- OS detection (supports **Ubuntu 22.04 / jammy** only).
- Secure APT key management from the official Grafana repository.
- Fully non-interactive setup (no user prompts).
- Automatic Grafana service enablement and start.
- Random password generation for administrator account.
- Highlighted connection details after installation.

---

## Requirements
| Component | Requirement |
|------------|-------------|
| Operating System | Ubuntu 22.04 LTS (Jammy Jellyfish) |
| Privilege | root user (UID 0) |
| Internet Access | Required for package download |
| Dependencies | `git`, `apt`, `wget`, `systemctl`, `bash` >= 5 |

---

## Installation Flow
1. **Environment Preparation**  
   The script starts in `/tmp/` to ensure a clean workspace.

2. **Privilege Verification**  
   Runs the external module `check-root-privilege`.

3. **Distribution Validation**  
   Uses `find-os-version` to confirm the system is Ubuntu *Jammy (22.04)*.

4. **APT Setup**  
   - Refreshes headers using `apt-get update`  
   - Installs requirements: `apt-transport-https`, `net-tools`

5. **Repository Configuration**  
   - Downloads Grafana’s official GPG key and imports it.  
   - Adds the Grafana mirror into `/etc/apt/sources.list.d/grafana.list`.

6. **Grafana Installation**  
   - Updates package index again.  
   - Installs the `grafana` package via APT.

7. **Service Initialization**  
   - Stops Grafana server (if already running).  
   - Fixes database permissions for `/var/lib/grafana/grafana.db`.

8. **Admin Password Regeneration**  
   - Generates an 8-character random password using `/dev/random` and `md5sum`.
   - Applies it with `grafana-cli admin reset-admin-password`.

9. **Display Connection Details**  
   Prints credentials and service URL:
   ```bash
   [>] -------------------------------------------------------- [<]
   [>] admin password is : <generated-password>
   [>] You can access Grafana using : http://0.0.0.0:3000
   [>] -------------------------------------------------------- [<]
   ```

10. **Enable & Launch Grafana Service**  
    Finally enables service auto-start at boot:
    ```bash
    systemctl enable --now grafana-server
    ```

---

## Example Usage
```bash
sudo bash grafana-installer.sh
```
Example output:
```text
[>] -------------------------------------------------------- [<]
[>] admin password is : a5c0d39b
[>] You can access to grafana using : http://0.0.0.0:3000
[>] -------------------------------------------------------- [<]
```

---

## Integration Notes
This script depends on two internal submodules (GitLab self-hosted):
- [`check-root-privilege`](https://gitlab.homayouni.info/homayouni/check-root-privilege): verifies root user execution
- [`find-os-version`](https://gitlab.homayouni.info/homayouni/find-os-version): validates Ubuntu release (jammy)

When invoking from another automation suite (e.g., a full stack setup), ensure these submodules are accessible from the same network or mirrored locally.

---

## Troubleshooting
| Scenario | Explanation | Recommended Action |
|-----------|--------------|--------------------|
| `Permission denied. use root user` | Script executed under non-root user | Run with `sudo` or login as root |
| `Only jammy distribution supported` | Detected OS is not Ubuntu 22.04 | Modify script or wait for newer release support |
| GPG key import failure | Network or repo issue | Verify connectivity to `packages.grafana.com` |
| Web interface not accessible | Firewall or port 3000 blocked | Allow TCP/3000 via `ufw` or cloud firewall |

---

## Output Summary
At successful installation, Grafana is installed as a systemd service:
```bash
systemctl status grafana-server
```
It listens on port **3000** (`http://0.0.0.0:3000`) with an automatically generated admin password.

---

## Security Considerations
- The password generation method uses `/dev/random`, ensuring entropy from the kernel’s hardware RNG pool.
- Output is displayed in plain text; for production use redirect it to a secure log.
- Post-installation, consider storing password securely (e.g., in a vault).

---

## License

The Hand Project is licensed under the GNU General Public License v3.0 (GPL‑3.0).

You are free to use, modify, and distribute this software, provided that:
- All redistributions must include the same license and attribution.
- Any derivative work must be released under GPL‑3.0 as well.
- There is no warranty; this software is provided “as is”.

For full license terms, see: [https://www.gnu.org/licenses/gpl-3.0.txt](https://www.gnu.org/licenses/gpl-3.0.txt)

---

## Author Notes
This script is part of the **Homayouni.info Infrastructure Toolkit**, a collection of deployment and observability automation utilities designed for reliability and minimal user intervention.

---

## Credits
- **Developed and maintained** – *Iman Homayouni*  
- **Documentation** – *ChatGPT (OpenAI)*  
© 2025 Homayouni.info
