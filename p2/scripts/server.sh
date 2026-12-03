# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    server.sh                                          :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: abdsalah <abdsalah@student.42amman.com>    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/03 15:15:01 by abdsalah          #+#    #+#              #
#    Updated: 2026/12/03 15:15:02 by abdsalah         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

curl -sfL https://get.k3s.io |  K3S_KUBECONFIG_MODE="0640" K3S_KUBECONFIG_GROUP="vagrant" sh -

/usr/local/bin/kubectl apply -f /vagrant/apps/app1/app1.yaml
/usr/local/bin/kubectl apply -f /vagrant/apps/app2/app2.yaml
/usr/local/bin/kubectl apply -f /vagrant/apps/app3/app3.yaml
