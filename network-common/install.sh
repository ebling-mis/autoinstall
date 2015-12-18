#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Securing network interfaces during kernel boot
echo -en "$UNKNOWN Securing network interfaces during kernel boot..."
sed -i -e 's?^#\(.*rp_filter.*\)?\1?' -e 's?^#\(.*tcp_syncookies.*\)?\1?' -e 's?^#\(.*accept_redirects.*\)?\1?' -e 's?^#\(.*log_martians.*\)?\1?' /etc/sysctl.conf
retval_sysctl_1=$?
sysctl -p &> /dev/null
retval_sysctl_2=$?
if [ $retval_sysctl_1 -eq 0 ] && [ $retval_sysctl_2 -eq 0 ]; then
    log "activated rm_filters, tcp_syncookies, accept_redirects and log_martians in /etc/sysctl.conf"
    echo -en "\r$OK Network interfaces secured during kernel boot       \n"
else
    log "error: failed to secure network interfaces during kernel boot"
    echo -en "\r$FAIL Failed to secure network interfaces during kernel boot!\n"
    retval=1
fi

# Installing iptables (for the firewall)
package-install iptables
[ $? -eq 0 ] || retval=1

# Installing knockd (port-knocking both for server and client)
package-install knockd
[ $? -eq 0 ] || retval=1

# Return value
exit $retval

