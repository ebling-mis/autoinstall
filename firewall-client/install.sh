#!/bin/bash

# Dependancies
DEPENDENCIES="nftables.conf"

# Load environment
. env.sh || exit 1

# Installing nftables
package-install nftables || retval=1

# Installing the firewall script
echo -en "$UNKNOWN Configuring package nftables..."
cp nftables.conf /etc/nftables.conf
chmod 700 /etc/nftables.conf
chown root:root /etc/nftables.conf
log "installed /etc/nftables.conf"

# Activating daemon at system boot, before 'networking'
if systemctl enable nftables.service &> /dev/null; then
    log "nftables service enabled in systemd"
else
    log "error: failed to enable nftables in systemd"
    echo -en "\r$FAIL Failed to enable firewall daemon in systemd!\n"
    exit 1
fi
# Restaring service
systemctl restart nftables.service &> /dev/null
echo -en "\r$OK Package configuration completed: nftables\n"

# Return value
exit $retval

