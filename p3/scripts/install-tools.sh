#!/usr/bin/bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y ca-certificates docker.io snapd wget kubectl
sudo systemctl enable --now docker

sudo usermod -aG docker "$(id -un)" 

printf '\nalias k=kubectl\n' >> "$HOME/.bashrc"

wget -q -O - https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

sudo -H -u "$(id -un)" -g docker /usr/local/bin/k3d cluster create inception-of-things

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dev --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=120s
kubectl apply -n argocd -f "$(dirname "$0")/../confs/manifest.yaml"
