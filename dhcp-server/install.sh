#!/bin/bash

# Dependancies
DEPENDENCIES="dhcpd.conf isc-dhcp-server"

# Load environment
. env.sh || exit 1

# Asking for DHCP/DNS domain name
required-var DOMAIN_NAME "domain name"
required-var IFACE_LAN "LAN network interface name"
# Installing DHCP server
package-install isc-dhcp-server
if [ $? -eq 0 ]; then
    # Interfaces configuration file
    cp isc-dhcp-server /etc/default/isc-dhcp-server
    sed -i 's/INTERFACES=".*"/INTERFACES="'"$IFACE_LAN"'"/g' /etc/default/isc-dhcp-server
    log "isc-dhcp-server interfaces file copied and updated"
    # Main configuration file
    cp dhcpd.conf /etc/dhcp/dhcpd.conf
    sed -i 's?^server-name "\(.*\)";$?server-name "dhcp.'"$DOMAIN_NAME"'";?1' /etc/dhcp/dhcpd.conf
    sed -i 's?^option domain-name "\(.*\)";$?option domain-name "'"$DOMAIN_NAME"'";?1' /etc/dhcp/dhcpd.conf
    log "new dhcpd.conf configuration file copied and updated"
    # Restarting daemon
    if systemctl restart isc-dhcp-server.service &> /dev/null; then
        log "DHCP server configuration successfully reloaded"
        echo -en "$OK DHCP server configuration successfully reloaded\n"
    else
        log "error: failed to reload DHCP server configuration"
        echo -en "$FAIL Failed to reload DHCP server configuration!\n"
        retval=1
    fi
else
    retval=1
fi

# Open ports in firewall
# We need to have a server version of the firewall to do that
echo -en "$UNKNOWN Reconfiguring firewall..."
if [ -f /etc/init.d/firewall ] && grep -q "FIREWALL_VERSION=server" /etc/init.d/firewall; then
    # Uncomment the lines related to dhcp in /etc/init.d/firewall
    sed -i -e 's/\(.*\)#\(.* --dport bootps .*\)/\1\2/g' /etc/init.d/firewall
    if systemctl restart firewall.service &> /dev/null; then
        log "firewall configuration successfully updated"
        echo -en "\r$OK Successfully reconfigured firewall\n"
    else
        log "error: failed to reload firewall"
        echo -en "\r$FAIL Failed to reload firewall!\n"
        retval=1
    fi
else
    log "error: firewall is not configured or the wrong version is installed, you must run this script *after* firewall-server!"
    echo -en "\r$FAIL Error: firewall is not configured or the wrong version is installed!\n"
    retval=1
fi

# Return value
exit $retval

