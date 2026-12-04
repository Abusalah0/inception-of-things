# inception-of-things

Im using opensuse tumbleweed as the base image, since HCP images are getting deprecated.

for p1 the server machine has 2048 megabytes ram because this is the minimum required by k3s for a server machine.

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
