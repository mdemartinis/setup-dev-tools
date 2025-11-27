# setup-dev-tools

Automated bootstrap for fresh Ubuntu or WSL2 environments used by developers/DevOps engineers.
The repository ships an Ansible playbook that installs a curated toolset (Docker, Terraform, AWS CLI, Git Credential Manager, kubectl, Doppler CLI, etc.), plus helper scripts that keep the workflow repeatable and idempotent.

## Repository layout

- `ansible-dev-tools/main.yml` – selector playbook that wires shared prep tasks with per-tool installers.
- `ansible-dev-tools/tasks/` – one task file per tool (`docker.yml`, `git-tools.yml`, `aws-cli.yml`, `terraform.yml`, `kubectl.yml`, `doppler.yml`). Each task file is idempotent and safe to rerun.
- `ansible-dev-tools/install.sh` – installs Ansible and base dependencies on a vanilla Ubuntu/WSL2 image.
- `ansible-dev-tools/run-playbook.sh` – convenience wrapper that calls the playbook with an optional tool allowlist.

## Prerequisites

- Ubuntu 24.04+ (native or WSL2) with `sudo` access.
- Git (used only to clone this repo; installed again by the playbook if missing).
- Internet access to reach the public package repositories referenced in the task files.

## Quick start

```bash
git clone https://github.com/<org>/personal/setup-dev-tools.git
cd setup-dev-tools

# 1. Install Ansible and supporting packages (runs as root)
sudo ./ansible-dev-tools/install.sh

# 2. Install every tool (default behavior)
./ansible-dev-tools/run-playbook.sh

# or explicitly request all tools
./ansible-dev-tools/run-playbook.sh all
```

The playbook is idempotent: rerunning any of the commands above only downloads or configures components that are missing or outdated and otherwise reports `ok`.

## Selecting specific tools

Pass a comma-separated list (no spaces required) to the wrapper script:

```bash
# Only Docker, Terraform, kubectl, and AWS CLI
./ansible-dev-tools/run-playbook.sh docker,terraform,kubectl,aws-cli
```

Under the hood this injects the `install_tools` extra var, so you can also call Ansible directly:

```bash
ansible-playbook ansible-dev-tools/main.yml \
  -e 'install_tools=["docker","git-tools","kubectl"]'
```

If you omit `install_tools` (or use the `all` keyword), the playbook installs every tool listed in `tool_tasks`.

## Supported tools & knobs

| Tool key      | What it installs                                                    | Notable vars / notes                                  |
|---------------|---------------------------------------------------------------------|-------------------------------------------------------|
| `docker`      | Docker Engine + Buildx + Compose plugin, enables service + group    | —                                                     |
| `doppler`     | Doppler CLI via official shell installer                            | Idempotent via `creates=/usr/local/bin/doppler`       |
| `git-tools`   | Configures git credential store, installs Git Credential Manager    | `gcm_version` (`latest` by default)                   |
| `aws-cli`     | AWS CLI v2 (zip installer)                                          | Skips install if `aws --version` already present      |
| `terraform`   | HashiCorp repo + Terraform binary                                   | —                                                     |
| `kubectl`     | kubectl binary from dl.k8s.io with checksum verification            | `kubectl_version` (`latest` by default)               |
| `kube-tools`  | `kubectx` and `kubens` binaries from GitHub releases                | `kube_tools_version` (`latest` by default)            |
| `openvpn`     | OpenVPN 3 CLI from packages.openvpn.net                             | —                                                     |
| `nodejs`*     | NodeSource repo + Node.js 24.x (task referenced in playbook)        | `nodejs_version`                                      |

`*` The `nodejs` entry is wired in the playbook; ensure the corresponding task file exists before selecting it.

You can override any of the vars above via `ansible-playbook ... -e 'kubectl_version=v1.30.2'`, etc.

## Troubleshooting tips

- **Permission errors**: the playbook runs with `become: yes`. Make sure your user can `sudo` without a password or enter it when prompted.
- **Repository key issues**: rerun with `-vvv` to inspect which GPG download failed. The tasks only download keys when the keyring file is missing.
- **Custom package mirrors**: edit the relevant task files (e.g., `tasks/docker.yml`, `tasks/terraform.yml`) to point at your internal mirrors or mirrored key files.

## Contributing

1. **Add a task file per tool** – follow the existing pattern under `ansible-dev-tools/tasks/`. Ensure every mutating operation is idempotent (`creates`, `when` guards, version checks).
2. **Register the tool** – append it to the `tool_tasks` map in `main.yml` and document any new variables in this README.
3. **Keep scripts in sync** – update `run-playbook.sh` examples if your tool should be in the default set.
4. **Testing** – run `ansible-playbook ansible-dev-tools/main.yml -e 'install_tools=["your-tool"]'` at least twice to confirm idempotency. Add `-e "ANSIBLE_STDOUT_CALLBACK=debug"` if you need more insight.
5. **Style** – prefer Ansible built-in modules over shell commands, add `changed_when`/`failed_when` guards for read-only checks, and keep comments concise.

Please open a pull request describing the motivation for new tools or changes, along with any manual test evidence (command output snippets are enough). Continuous improvements to documentation and helper scripts are always welcome.