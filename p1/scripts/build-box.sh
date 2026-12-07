#!/usr/bin/env bash
set -euo pipefail

box_name=iot-opensuse-wicked-libvirt.box
upstream=https://download.opensuse.org/tumbleweed/appliances/Tumbleweed.x86_64-libvirt.box
script_dir=$(cd "$(dirname "$0")" && pwd)
output_dir="$script_dir/../boxes"
output="$output_dir/$box_name"

for tool in wget sha256sum tar qemu-nbd systemctl; do
    command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done

if [ -f "$output" ]; then
    echo "Box already exists: $output"
    exit 0
fi

mkdir -p "$output_dir"
work_dir=$(mktemp -d)
nbd_device=
mounted=false
cleanup() {
    if [ "$mounted" = true ]; then
        sudo umount "$work_dir/root"
    fi
    if [ -n "$nbd_device" ]; then
        sudo qemu-nbd --disconnect "$nbd_device"
    fi
    rm -rf "$work_dir"
}
trap cleanup EXIT

echo "Downloading the official openSUSE libvirt box"
wget -q -O "$work_dir/upstream.box" "$upstream"
wget -q -O "$work_dir/upstream.sha256" "$upstream.sha256"
expected=$(awk '{print $1; exit}' "$work_dir/upstream.sha256")
actual=$(sha256sum "$work_dir/upstream.box" | awk '{print $1}')
if [ "$actual" != "$expected" ]; then
    echo "Upstream box checksum mismatch" >&2
    exit 1
fi

mkdir "$work_dir/unpacked"
tar -xf "$work_dir/upstream.box" -C "$work_dir/unpacked"
test -f "$work_dir/unpacked/box.img"
test -f "$work_dir/unpacked/metadata.json"
test -f "$work_dir/unpacked/Vagrantfile"

echo "Enabling Wicked in the clean box image"
sudo modprobe nbd max_part=8
for candidate in /dev/nbd{0..15}; do
    if [ -b "$candidate" ] && [ ! -e "/sys/block/${candidate##*/}/pid" ]; then
        nbd_device=$candidate
        break
    fi
done
if [ -z "$nbd_device" ]; then
    echo "No free NBD device found" >&2
    exit 1
fi
sudo qemu-nbd --fork --connect="$nbd_device" "$work_dir/unpacked/box.img"
for attempt in {1..10}; do
    [ -b "${nbd_device}p3" ] && break
    sleep 1
done
test -b "${nbd_device}p3"
mkdir "$work_dir/root"
sudo mount "${nbd_device}p3" "$work_dir/root"
mounted=true
sudo systemctl --root="$work_dir/root" enable wicked.service
sudo truncate -s 0 "$work_dir/root/etc/machine-id"
sudo umount "$work_dir/root"
mounted=false
sudo qemu-nbd --disconnect "$nbd_device"
nbd_device=

echo "Packaging $box_name"
tar -czf "$output.tmp" -C "$work_dir/unpacked" metadata.json Vagrantfile box.img
mv "$output.tmp" "$output"
(cd "$output_dir" && sha256sum "$box_name" > "$box_name.sha256")
echo "Box ready: $output"
