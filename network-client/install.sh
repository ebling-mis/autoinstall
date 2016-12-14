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
            echo -en "$OK Package configuration completed: macchanger\n"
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
    echo -en "$WARN macchanger installation disabled in vars.sh\n"
    retval=1
fi

# Return value
exit $retval

