curl -sfL https://get.k3s.io |  K3S_KUBECONFIG_MODE="0640" K3S_KUBECONFIG_GROUP="vagrant" sh -

cat /var/lib/rancher/k3s/server/token > /vagrant/k3s_token.tmp
mv /vagrant/k3s_token.tmp /vagrant/k3s_token
