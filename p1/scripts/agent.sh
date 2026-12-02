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
