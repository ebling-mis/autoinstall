#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Installing and configuring less as default pager
if package_install less; then
    start_doing "Configuring less"
    pager_alternative=$(update-alternatives --list pager | grep less)
    if update-alternatives --set pager $pager_alternative > /dev/null 2>&1; then
        log "less set as default pager"
        finished_doing "$OK" "Package configuration completed: less"
    else
        log "error: less is not the default pager, update-alternatives failed"
        finished_doing "$WARN" "Failed to configure less!"
        retval=1
    fi
else
    retval=1
fi

# Installing most (can handle color, for man-pages only)
package_install most || retval=1

# Return value
exit $retval

