# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    agent.sh                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: abdsalah <abdsalah@student.42amman.com>    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/03 15:14:47 by abdsalah          #+#    #+#              #
#    Updated: 2026/12/03 15:14:48 by abdsalah         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

tries=0
until [ -s /vagrant/k3s_token ]; do
    tries=$((tries + 1))
    if [ "$tries" -ge 180 ]; then
        echo "K3s token did not appear" >&2
        exit 1
    fi
    sleep 1
done

curl -sfL https://get.k3s.io | K3S_URL=https://$1:6443 K3S_TOKEN=$(cat /vagrant/k3s_token) sh -
printf 'alias k=kubectl\n' > /etc/profile.d/k.sh
