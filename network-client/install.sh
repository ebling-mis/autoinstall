#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing macchanger if selected in vars.sh
if [ $USE_MACCHANGER -ne 0 ]; then
    # To avoid dialog prompt (use debconf-get-selections in package debconf-utils to get the echo line to put here for your package)
    echo "macchanger macchanger/automatically_run boolean true" | debconf-set-selections &> /dev/null
    package-install macchanger
    if [ $? -eq 0 ]; then
        sed -i "s/^ENABLE_ON_POST_UP_DOWN=\(.*\)/ENABLE_ON_POST_UP_DOWN=true/g" /etc/default/macchanger
        if [ $? -eq 0 ]; then
            log "macchanger activated at each post-up-down"
            sed -i "s?/usr/bin/\${package} -e \$IFACE?/usr/bin/\${package} -r \$IFACE?g" /etc/macchanger/ifupdown.sh
            log "macchanger now choose random MAC adresses"
            echo -en "$OK Configuration complete: macchanger\n"
        else
            log "error: failed to activate macchanger at each post-up-down"
            echo -en "$FAIL Wailed to activate macchanger at each post-up-down!\n"
            retval=1
        fi
    else
        retval=1
    fi
else
    log "warning: macchanger installation disabled in vars.sh"
    echo -en "$WARN: macchanger installation disabled in vars.sh\n"
    retval=1
fi

# Securing network interfaces since we are not a rooter
echo -en "$UNKNOWN Securing network interfaces..."
sed -i -e 's?^#\(.*send_redirects.*\)?\1?' -e 's?^#\(.*accept_source_route.*\)?\1?' /etc/sysctl.conf
retval_sysctl_1=$?
sysctl -p &> /dev/null
retval_sysctl_2=$?
if [ $retval_sysctl_1 -eq 0 ] && [ $retval_sysctl_2 -eq 0 ]; then
    log "activated send_redirects and accept_source_route in /etc/sysctl.conf"
    echo -en "\r$OK Network interfaces secured       \n"
else
    log "error: failed to secure network interfaces for a client"
    echo -en "\r$FAIL Failed to secure network interfaces for a client!\n"
    retval=1
fi

# Return value
exit $retval

