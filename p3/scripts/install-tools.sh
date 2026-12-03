#!/usr/bin/bash

sudo apt-get update
sudo apt-get install -y ca-certificates docker.io 
sudo systemctl enable --now docker

sudo snap install kubectl --classic

wget -q -O - https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
