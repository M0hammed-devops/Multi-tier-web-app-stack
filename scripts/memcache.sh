#!/bin/bash

dnf install epel-release -y
dnf install memcached -y

systemctl start memcached
systemctl enable memcached

# Listen on all IPv4 addresses, with the UDP port from the course
sed -i 's/^OPTIONS=.*/OPTIONS="-l 0.0.0.0 -U 11111"/' /etc/sysconfig/memcached

systemctl restart memcached

# Open the ports (only if the firewall is running)
if systemctl is-active --quiet firewalld; then
  firewall-cmd --add-port=11211/tcp
  firewall-cmd --add-port=11111/udp
  firewall-cmd --runtime-to-permanent
fi