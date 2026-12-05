# inception-of-things

Im using opensuse tumbleweed as the base image, since HCP images are getting deprecated.

## Project parts

### Part 1: K3s and Vagrant

Two openSUSE Vagrant machines run a K3s cluster: one server at `192.168.56.110` and one agent at `192.168.56.111`.

```mermaid
flowchart LR
    Host["Host<br/>Vagrant"] --> Server["abdsalahS<br/>K3s server<br/>192.168.56.110"]
    Host --> Agent["abdsalahSW<br/>K3s agent<br/>192.168.56.111"]
    Agent -->|joins| Server
```

From the repository root in the Ubuntu VM:

```sh
cd p1
vagrant up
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

The Ubuntu VM has Vagrant 2.4.9, the `vagrant-libvirt` 0.12.2 plugin, libvirt 12.0.0, and QEMU 10.2.1. The relevant Ubuntu packages are:

```sh
sudo apt update
sudo apt install -y vagrant qemu-system-x86 qemu-utils \
  libvirt-daemon-system libvirt-daemon-driver-qemu libvirt-clients \
  nfs-kernel-server nfs-common rpcbind ufw \
  build-essential libvirt-dev ruby-dev pkg-config
vagrant plugin install vagrant-libvirt
sudo usermod -aG libvirt "$USER"
```

Log out and back in after adding the user to the `libvirt` group. VirtualBox is also installed in the Ubuntu VM from the earlier attempt, but it is not the provider used by these Vagrantfiles. The openSUSE Tumbleweed box comes from the distribution's download server through `config.vm.box_url` in each Vagrantfile, rather than the HashiCorp box registry.

An important note is to add the HashiCorp repo to apt before installing vagrant.

### Part 1 NFS access

The Ubuntu VM's UFW firewall initially blocked the Part 1 guests from mounting the NFS share. The libvirt guest network uses `virbr1` at `192.168.121.1/24` in this VM. Allow NFSv4's TCP port only from that network:

```sh
sudo ufw allow in on virbr1 from 192.168.121.0/24 to 192.168.121.1 port 2049 proto tcp
```

The NFS server and `rpcbind` services are enabled on the Ubuntu VM. If libvirt assigns a different bridge or subnet after moving the Ubuntu VM, check `ip -br addr` and adjust the firewall rule accordingly.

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
