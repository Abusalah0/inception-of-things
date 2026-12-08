#!/usr/bin/env bash

set -eo pipefail

# Vagrant's Fedora guest networking still writes legacy ifcfg files. Configure
# the private interface through NetworkManager instead.
private_connection=$(nmcli -g GENERAL.CONNECTION device show ens6)
nmcli connection modify "$private_connection" ipv4.method manual ipv4.addresses 192.168.56.110/24 ipv4.never-default yes
nmcli connection up "$private_connection" ifname ens6

curl -sfL https://get.k3s.io |  K3S_KUBECONFIG_MODE="0640" K3S_KUBECONFIG_GROUP="vagrant" sh -
printf 'alias k=kubectl\n' > /etc/profile.d/k.sh

/usr/local/bin/kubectl apply -f /vagrant/confs/apps/app1/app1.yaml
/usr/local/bin/kubectl apply -f /vagrant/confs/apps/app2/app2.yaml
/usr/local/bin/kubectl apply -f /vagrant/confs/apps/app3/app3.yaml
/usr/local/bin/kubectl apply -f /vagrant/confs/apps/ingress.yaml
