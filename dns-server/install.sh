#!/bin/bash

# Dependancies
DEPENDENCIES="db.10 db.mydomain named.conf.local named.conf.options"

# Load environment
. env.sh || exit 1

# Asking for DHCP/DNS domain name & root email address
required-var DOMAIN_NAME "domain name"
required-var MAIL_ROOT "root email address"
# Installing DNS Bind9 server
# TODO: switch to another, more secured, DNS server!
package-install bind9
if [ $? -eq 0 ]; then
    # Copy configuration files
    cp named.conf.options /etc/bind/named.conf.options
    log "named.conf.options configuration file copied"
    cp named.conf.local /etc/bind/named.conf.local
    sed -i 's?mydomain?'"$DOMAIN_NAME"'?g' /etc/bind/named.conf.local # Substitute domain name
    # Substitute '@' in $MAIL_ROOT for bind9
    MAIL_ROOT_BIND=$(echo $MAIL_ROOT | sed -e 's?@?.?g')
    log "named.conf.local configuration file copied and updated"
    # Copy zone files
    cp db.10 /etc/bind/db.10 &> /dev/null
    sed -i -e 's?mydomain?'"$DOMAIN_NAME"'?g' -e 's?hostname?'"$(hostname)"'?g' -e 's?emailroot?'"$MAIL_ROOT_BIND"'?g' /etc/bind/db.10
    cp db.mydomain /etc/bind/db.$DOMAIN_NAME &> /dev/null
    sed -i -e 's?mydomain?'"$DOMAIN_NAME"'?g' -e 's?hostname?'"$(hostname)"'?g' -e 's?emailroot?'"$MAIL_ROOT_BIND"'?g' /etc/bind/db.$DOMAIN_NAME
    log "zone files copied and updated"
    log "warning: you will need to edit files /etc/bind/db.10 and db.$DOMAIN_NAME to configure your DNS records"
    # Restarting daemon
    if systemctl restart bind9.service &> /dev/null; then
        log "DNS server configuration successfully reloaded"
        echo -en "$OK DNS server configuration successfully reloaded\n"
        echo -en "$WARN You will need to edit some files manually, see log file\n"
    else
        log "error: failed to reload DNS server configuration"
        echo -en "$FAIL Failed to reload DNS server configuration!\n"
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
    sed -i -e 's/\(.*\)#\(.* --dport domain .*\)/\1\2/g' /etc/init.d/firewall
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

