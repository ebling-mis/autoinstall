#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing and configuring less as default pager
package-install less
if [ $? -eq 0 ]; then
    if update-alternatives --set pager /bin/less &> /dev/null; then
        log "less set as default pager"
        echo -en "$OK Package configuration completed: less\n"
    else
        log "error: less is not the default pager, update-alternatives failed"
        echo -en "$WARN Failed to configure less!\n"
        retval=1
    fi
else
    retval=1
fi

# Installing most (can handle color, for man-pages only)
package-install most
[ $? -eq 0 ] || retval=1

# Return value
exit $retval

