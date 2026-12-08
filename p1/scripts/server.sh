#!/usr/bin/env bash
# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    server.sh                                          :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: abdsalah <abdsalah@student.42amman.com>    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/03 15:14:50 by abdsalah          #+#    #+#              #
#    Updated: 2026/12/03 15:14:50 by abdsalah         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

set -eo pipefail

rm -f /vagrant/k3s_token
private_connection=$(nmcli -g GENERAL.CONNECTION device show ens6)
nmcli connection modify "$private_connection" ipv4.method manual ipv4.addresses 192.168.56.110/24 ipv4.never-default yes
nmcli connection up "$private_connection" ifname ens6

curl -sfL https://get.k3s.io | K3S_KUBECONFIG_MODE="0640" K3S_KUBECONFIG_GROUP="vagrant" INSTALL_K3S_EXEC="server --node-ip 192.168.56.110 --disable traefik --disable servicelb --disable metrics-server" sh -
printf 'alias k=kubectl\n' > /etc/profile.d/k.sh

cat /var/lib/rancher/k3s/server/token > /vagrant/k3s_token.tmp
mv /vagrant/k3s_token.tmp /vagrant/k3s_token
