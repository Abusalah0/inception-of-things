# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    agent.sh                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: abdsalah <abdsalah@student.42amman.com>    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/03 15:14:47 by abdsalah          #+#    #+#              #
#    Updated: 2026/12/05 20:50:03 by abdsalah         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

printf 'BOOTPROTO=static\nIPADDR=192.168.56.111/24\nSTARTMODE=auto\n' > /etc/sysconfig/network/ifcfg-eth1
wicked ifup eth1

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

curl -sfL https://get.k3s.io | K3S_URL=https://$1:6443 K3S_TOKEN=$(cat /vagrant/k3s_token) sh -
printf 'alias k=kubectl\n' > /etc/profile.d/k.sh
