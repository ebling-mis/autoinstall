#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Installing macchanger according to configuration
if [ "$install_macchanger" = "true" ]; then
    # To avoid dialog prompt (use debconf-get-selections in package debconf-utils to get the echo line to put here for your package)
    echo "macchanger macchanger/automatically_run boolean true" | debconf-set-selections > /dev/null 2>&1
    if package_install macchanger; then
        start_doing "Configuring macchanger"
        if sed -i "s/^ENABLE_ON_POST_UP_DOWN=\(.*\)/ENABLE_ON_POST_UP_DOWN=true/g" /etc/default/macchanger; then
            log "macchanger activated at each post-up-down"
            sed -i "s?/usr/bin/\${package} -e \$IFACE?/usr/bin/\${package} -r \$IFACE?g" /etc/macchanger/ifupdown.sh
            log "macchanger now choose random MAC adresses"
            finished_doing "$OK" "Package configuration completed: macchanger"
        else
            log "error: failed to activate macchanger at each post-up-down"
            finished_doing "$FAIL" "Failed to activate macchanger at each post-up-down!"
            retval=1
        fi
    else
        retval=1
    fi
else
    log "warning: macchanger installation disabled in configuration file"
    finished_doing "$WARN" "macchanger installation disabled in configuration file"
    retval=1
fi

# Return value
exit $retval

