# inception-of-things

Parts 1 and 2 use the official Fedora Cloud 45 libvirt box published by Fedora, without the HCP Vagrant registry.
<br>
official Fedora 45 box has a known bug when setting private static IPs there are workaround like this [one](https://github.com/hashicorp/vagrant/issues/13679), I choose to configure the interfaces in the provisioning script.

## Project parts

### Part 1: K3s and Vagrant

Two Fedora Vagrant machines run a K3s cluster: one server at `192.168.56.110` and one agent at `192.168.56.111`. Part 1 disables the unused Traefik, ServiceLB, and metrics server add-ons to keep the two-machine test light.

```mermaid
flowchart LR
    Host["Host<br/>Vagrant"] --> Server["abdsalahS<br/>K3s server<br/>192.168.56.110"]
    Host --> Agent["abdsalahSW<br/>K3s agent<br/>192.168.56.111"]
    Agent -->|joins| Server
```

From the repository root in the Debian VM:

```sh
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

From the repository root in the Debian VM:

```sh
cd p2
vagrant up
vagrant ssh abdsalahS
k get pods
k get deployments
k get ingress
```

### Part 3: K3d and Argo CD

K3d runs a cluster directly in the development VM. Argo CD deploys the app into the `dev` namespace from a public GitHub repository and updates it when the image changes from `v1` to `v2`.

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

## Debian development VM setup

The Vagrant host is a **Debian 13 (Trixie) VirtualBox VM**. It runs the Fedora guests through libvirt. Nested KVM stalled during Fedora boot in this VM, so Parts 1 and 2 select QEMU software emulation (`lv.driver = "qemu"`). Guest boot and provisioning therefore take longer than with KVM.

Install Vagrant and the libvirt provider from Debian's repositories. Do not use the Ubuntu-specific APT instructions or install a second `vagrant-libvirt` plugin from RubyGems.

```sh
sudo apt update
sudo apt install -y git vagrant vagrant-libvirt qemu-system-x86 qemu-utils \
  libvirt-daemon-system libvirt-daemon-driver-qemu libvirt-daemon-config-network \
  libvirt-clients nfs-kernel-server nfs-common rpcbind
sudo usermod -aG libvirt,kvm "$USER"
sudo systemctl enable --now libvirtd nfs-kernel-server rpcbind
```

Log out and back in to activate the new group memberships. Check the libvirt network with `virsh -c qemu:///system net-list --all`. If `default` is inactive, start it with `virsh -c qemu:///system net-start default`, then enable it at boot with `virsh -c qemu:///system net-autostart default`.

Part 1 uses an NFSv4 share for its join token. The Vagrantfile sets `nfs_udp: false`, following [Fedora's NFS guidance](https://developer.fedoraproject.org/tools/vagrant/vagrant-nfs.html). The Debian host supplies NFS through `nfs-kernel-server`; Fedora's `nfs-utils` and `firewall-cmd` host instructions do not apply to Debian. Vagrant may ask for the Debian user's sudo password when it exports the share.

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
