#!/bin/sh

# Dependancies
DEPENDENCIES="nftables.conf"

# Load environment
. ./env.sh || exit 1

# Installing nftables
package_install nftables || retval=1

# Installing the firewall script
start_doing "Configuring package nftables"
cp nftables.conf /etc/nftables.conf
chmod 600 /etc/nftables.conf
chown root:root /etc/nftables.conf
log "installed /etc/nftables.conf"

# Activating daemon at system boot, before 'networking'
if systemctl enable nftables.service > /dev/null 2>&1; then
    log "nftables service enabled in systemd"
else
    log "error: failed to enable nftables in systemd"
    finished_doing "$FAIL" "Failed to enable firewall daemon in systemd!"
    exit 1
fi
# Restaring service
systemctl restart nftables.service > /dev/null 2>&1
finished_doing "$OK" "Package configuration completed: nftables"

# Return value
exit $retval

