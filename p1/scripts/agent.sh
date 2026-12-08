#!/usr/bin/env bash

set -eo pipefail

private_connection=$(nmcli -g GENERAL.CONNECTION device show ens6)
nmcli connection modify "$private_connection" ipv4.method manual ipv4.addresses 192.168.56.111/24 ipv4.never-default yes
nmcli connection up "$private_connection" ifname ens6

deadline=$(( $(date +%s) + 900 ))
echo "Waiting for the server's current K3s token"
until [ -s /vagrant/k3s_token ] &&
    [ "$(cut -c4-67 /vagrant/k3s_token)" = "$(curl -sk --connect-timeout 2 --max-time 5 "https://$1:6443/cacerts" | sha256sum | cut -d ' ' -f1)" ]; do
    if [ "$(date +%s)" -ge "$deadline" ]; then
        echo "The server's current K3s token did not become available" >&2
        exit 1
    fi
    sleep 1
done

curl -sfL https://get.k3s.io | K3S_URL=https://$1:6443 K3S_TOKEN=$(cat /vagrant/k3s_token) INSTALL_K3S_EXEC="agent --node-ip 192.168.56.111" sh -
printf 'alias k=kubectl\n' > /etc/profile.d/k.sh
