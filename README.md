# inception-of-things

Im using opensuse tumbleweed as the base image, since HCP images are getting deprecated.

## Project parts

### Part 1: K3s and Vagrant

Two openSUSE Vagrant machines run a K3s cluster: one server at `192.168.56.110` and one agent at `192.168.56.111`. Part 1 disables the unused Traefik, ServiceLB, and metrics server add-ons to keep the two-machine test light.

```mermaid
flowchart LR
    Host["Host<br/>Vagrant"] --> Server["abdsalahS<br/>K3s server<br/>192.168.56.110"]
    Host --> Agent["abdsalahSW<br/>K3s agent<br/>192.168.56.111"]
    Agent -->|joins| Server
```

From the repository root in the Ubuntu VM:

```sh
./p1/scripts/build-box.sh
cd p1
vagrant up abdsalahS
vagrant up abdsalahSW
vagrant ssh abdsalahS
k get nodes
```

### Part 2: K3s applications

One Vagrant machine runs three web applications on K3s. An Ingress sends `app1.com` to app 1, `app2.com` to app 2, and other requests to app 3. App 2 has three replicas.

```mermaid
flowchart TB
    Host["Host browser"] --> Ingress
    subgraph K3s["K3s on abdsalahS"]
        Ingress["Ingress<br/>192.168.56.110"] -->|app1.com| App1["App 1"]
        Ingress -->|app2.com| App2["App 2<br/>3 replicas"]
        Ingress -->|other hosts| App3["App 3<br/>default"]
    end
```

From the repository root in the Ubuntu VM:

```sh
./p1/scripts/build-box.sh
cd p2
vagrant up
vagrant ssh abdsalahS
k get pods
k get deployments
k get ingress
```

### Part 3: K3d and Argo CD

K3d runs a cluster directly in the Ubuntu VM. Argo CD deploys the app into the `dev` namespace from a public GitHub repository and updates it when the image changes from `v1` to `v2`.

```mermaid
flowchart LR
    Host["Host"] -->|push| GitHub["Public GitHub repo"]
    GitHub -->|sync| Argo
    DockerHub["Docker Hub<br/>wil42/playground"] -->|pull image| App
    subgraph K3d["K3d cluster"]
        Argo["Argo CD<br/>argocd namespace"] -->|deploy| App["Playground app<br/>dev namespace"]
    end
    App -->|view| Host
```

To access the ArgoCD UI forward its service:

```bash
kubectl -n argocd port-forward svc/argocd-server 8080:443
```

## Ubuntu development VM setup

The project was developed inside an **Ubuntu 26.04.1 LTS VirtualBox VM**. The Ubuntu VM runs the Vagrant machines with the **libvirt provider and QEMU**. Nested VirtualBox guests failed in this VM, so the Vagrantfiles select QEMU (`lv.driver = "qemu"`). Without nested hardware virtualization, QEMU uses software emulation and booting the guests can take several minutes.

### Installed tools

The Ubuntu VM has Vagrant 2.4.9, the `vagrant-libvirt` 0.12.2 plugin, libvirt 12.0.0, and QEMU 10.2.1. Add [HashiCorp's APT repository](https://developer.hashicorp.com/vagrant/install) before installing Vagrant:

```sh
sudo apt update
sudo apt install -y wget gpg
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
. /etc/os-release
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com ${UBUNTU_CODENAME} main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update
sudo apt install -y vagrant qemu-system-x86 qemu-utils \
  libvirt-daemon-system libvirt-daemon-driver-qemu libvirt-clients \
  nfs-kernel-server nfs-common rpcbind ufw \
  build-essential libvirt-dev ruby-dev pkg-config
vagrant plugin install vagrant-libvirt
sudo usermod -aG libvirt "$USER"
```

Log out and back in after adding the user to the `libvirt` group. VirtualBox is also installed in the Ubuntu VM from the earlier attempt, but it is not the provider used by these Vagrantfiles.

Part 1 uses two QEMU guests. On the 8 GB Ubuntu VM, K3s startup needed 2 GB of swap. Create it once and keep it enabled after reboot:

```sh
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

Run `./p1/scripts/build-box.sh` once before starting Part 1 or Part 2. It downloads the official openSUSE Tumbleweed libvirt box, checks its SHA-256 checksum, enables Wicked in the clean image, and creates `p1/boxes/iot-opensuse-wicked-libvirt.box`. Both Vagrantfiles use that local box. The generated box is excluded from Git and can be rebuilt on another Ubuntu VM with the same command.

An important note is to add the HashiCorp repo to apt before installing vagrant.

### Part 1 NFS access

UFW blocked the Part 1 guests from mounting the NFS share. Disable it in the Ubuntu development VM before running `vagrant up`:

```sh
sudo systemctl enable --now nfs-kernel-server rpcbind
sudo ufw disable
```

## Resources

### Vagrant

* [Vagrant tutorials](https://developer.hashicorp.com/vagrant/tutorials)

### K3s

* [Create a Multi-Node Cluster in Kubernetes (K3s) using Vagrant](https://medium.com/@dharsannanantharamancreate-a-high-availabilty-lightweight-kubernetes-k3s-cluster-using-vagrant-822a1e025855)
* [K3s networking services](https://docs.k3s.io/networking/networking-services)

### K3D

* [K3D Kubernetes Tutorial: Local Clusters in Seconds [Step-by-Step]](https://www.youtube.com/watch?v=ErhVmAEOUBM&t=183s)

### ArgoCD

* [Getting Started](https://argo-cd.readthedocs.io/en/stable/getting_started/)
* [Core Concepts](https://argo-cd.readthedocs.io/en/stable/core_concepts/)
* [Automated Sync Policy](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/)
* [Application Specification](https://argo-cd.readthedocs.io/en/stable/user-guide/application-specification/)
