#!/bin/bash

# Dependancies
DEPENDENCIES="interfaces"

# Load environment
. env.sh || exit 1

# Configure network interfaces
# We suppose that the server has 2 network interfaces :
#  - ETH0 is connected to the internet
#  - ETH1 is connected to the LAN : 10.0.0.1/24
echo -en "$UNKNOWN Configuring network interfaces..."
cp interfaces /etc/network/interfaces
dmesg --console-off # Disable dmesg
systemctl restart networking &> /dev/null
sleep 20 # To solve a bug when no cable is connected to eth1 during installation
dhclient eth0 &> /dev/null
log "New configuration file for network interfaces installed"
echo -e "\r$OK New network interfaces configuration file installed"
dmesg --console-on # Re-enable dmesg

# Activating the kernel's packet forwarding
echo -en "$UNKNOWN Activating the kernel's packet forwarding..."
sed -i -e 's?^#\(net.ipv4.ip_forward=1\)$?\1?1' -e 's?^#\(net.ipv6.conf.all.forwarding=1\)$?\1?1' /etc/sysctl.conf
retval_sysctl_1=$?
sysctl -p &> /dev/null
retval_sysctl_2=$?
if [ $retval_sysctl_1 -eq 0 ] && [ $retval_sysctl_2 -eq 0 ]; then
    log "activated net.ipv4.ip_forward and net.ipv6.all.forwarding in /etc/sysctl.conf"
    echo -en "\r$OK Kernel's packet forwarding activated            \n"
else
    log "error: failed to activate the kernel's packet forwarding"
    echo -en "\r$FAIL Failed to activate the kernel's packet forwarding!\n"
    retval=1
fi

# Return value
exit $retval

