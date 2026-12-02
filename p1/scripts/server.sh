curl -sfL https://get.k3s.io | sh -

tries=0
until k3s kubectl get --raw=/readyz >/dev/null 2>&1; do
    tries=$((tries + 1))
    if [ "$tries" -ge 300 ]; then
        echo "K3s API did not become ready" >&2
        exit 1
    fi
    sleep 2
done

sudo mkdir -p /home/vagrant/.kube
sudo cp /etc/rancher/k3s/k3s.yaml /home/vagrant/.kube/config
sudo chown -R vagrant:vagrant /home/vagrant/.kube/config

cat /var/lib/rancher/k3s/server/token > /vagrant/k3s_token.tmp
mv /vagrant/k3s_token.tmp /vagrant/k3s_token
