#!/usr/bin/env bash
set -euo pipefail

# Installs Ansible and required apt dependencies so the playbooks can run.

if [[ $EUID -ne 0 ]]; then
  echo "Please re-run as root (sudo ./install.sh)" >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

apt update
apt install -y --no-install-recommends software-properties-common
apt-add-repository --yes --update ppa:ansible/ansible
apt install -y --no-install-recommends ansible python3-apt python3-pip

ansible --version
echo "Ansible installation complete."

