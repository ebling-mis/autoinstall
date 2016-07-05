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

