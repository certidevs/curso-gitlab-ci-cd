#!/bin/sh
set -e
claves=/etc/ssh/lab/$(hostname)
mkdir -p "$claves"
[ -f "$claves/ssh_host_ed25519_key" ] || ssh-keygen -q -t ed25519 -N "" -f "$claves/ssh_host_ed25519_key"
mkdir -p /home/deploy/.ssh
touch /etc/ssh/lab/authorized_keys
chmod 644 /etc/ssh/lab/authorized_keys
/usr/sbin/sshd -h "$claves/ssh_host_ed25519_key" \
  -o AuthorizedKeysFile=/etc/ssh/lab/authorized_keys -o StrictModes=no \
  -o PasswordAuthentication=no -o PermitRootLogin=no
exec dockerd-entrypoint.sh dockerd --group docker --host=unix:///var/run/docker.sock \
  --insecure-registry gitlab.localtest.me:5050
