#!/bin/bash

# Dependancies
DEPENDENCIES="firewall firewall.service"

# Load environment
. env.sh || exit 1

required-var IFACE_WEB "WEB network interface name"
required-var IFACE_LAN "LAN network interface name"

# Installing the firewall
echo -en "$UNKNOWN Installing the firewall..."
cp firewall /etc/init.d/firewall
chmod 700 /etc/init.d/firewall
chown root:root /etc/init.d/firewall
sed -i 's?_IFACE_WEB_?'"$IFACE_WEB"'?g' /etc/init.d/firewall
sed -i 's?_IFACE_LAN_?'"$IFACE_LAN"'?g' /etc/init.d/firewall
log "installing firewall script"
# Service file for systemd
cp firewall.service /lib/systemd/system/firewall.service
chmod 644 /lib/systemd/system/firewall.service
chown root:root /lib/systemd/system/firewall.service
log "installing firewall.service"
# Activating daemon at system boot, before 'networking'
if systemctl --system daemon-reload &> /dev/null && systemctl enable firewall.service &> /dev/null; then
    log "firewall registered in systemd"
else
    log "error: failed to register firewall script in systemd"
    echo -en "\r$FAIL Failed to register firewall daemon in systemd!\n"
    exit 1
fi
# Restaring service
systemctl restart firewall.service &> /dev/null
echo -en "\r$OK Firewall installed and activated\n"

# Return value
exit $retval

