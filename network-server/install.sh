#!/bin/bash

# Dependancies
DEPENDENCIES="interfaces"

# Load environment
. env.sh || exit 1

required-var IFACE_WEB "WEB network interface name"

# Asking for the LAN network interface name
ifaces_available=$(ip -o link | grep -vi "loopback\|$IFACE_WEB" | sed 's#[0-9]\+: \(.*\): .*#\1#g')
required-var IFACE_LAN "LAN network interface name [$(echo $ifaces_available | sed 's? ?/?g')]"

# Configure network interfaces
# We suppose that the server has 2 network interfaces :
#  - $IFACE_WEB is connected to the internet
#  - $IFACE_LAN is connected to the LAN : 10.0.0.1/24
echo -en "$UNKNOWN Configuring network interfaces..."
cp interfaces /etc/network/interfaces
sed -i 's?_IFACE_WEB_?'"$IFACE_WEB"'?g' /etc/network/interfaces
sed -i 's?_IFACE_LAN_?'"$IFACE_LAN"'?g' /etc/network/interfaces
dmesg --console-off # Disable dmesg
systemctl restart networking.service &> /dev/null
sleep 20 # To solve a bug when no cable is connected to $IFACE_LAN during installation
dhclient $IFACE_WEB &> /dev/null
log "New configuration file for network interfaces installed"
echo -e "\r$OK New network interfaces configuration file installed"
dmesg --console-on # Re-enable dmesg

# Updating kernel's network parameters for rooting and packet forwarding
echo -en "$UNKNOWN Updating the kernel's network parameters..."
sed -i -e 's?^#* *\(.*send_redirects.*\)=.*?\1= 1?g' \
       -e 's?^#* *\(.*accept_source_route.*\)=.*?\1= 1?g' \
       -e 's?^#* *\(.*ip_forward.*\)=.*?\1= 1?g' \
       -e 's?^#* *\(.*forwarding.*\)=.*?\1= 1?g' /etc/sysctl.conf
if [ $? -eq 0 ] && sysctl -p &> /dev/null; then
    log "activated packet forwarding, accept_source_route and send_redirects in /etc/sysctl.conf"
    echo -en "\r$OK New kernel's network parameters set            \n"
else
    log "error: failed to update the kernel's network parameters"
    echo -en "\r$FAIL Failed to update the kernel's network parameters!\n"
    retval=1
fi

# Return value
exit $retval

