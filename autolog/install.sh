#!/bin/bash

# Dependancies
DEPENDENCIES="autolog.conf"

# Load environment
. env.sh || exit 1

# Installing autolog to disconnect idle users
# Warning: this is meant to be done at the end of the auto-installation,
# otherwise it could disconnect the user executing it!
package-install autolog
if [ $? -eq 0 ]; then
    cp autolog.conf /etc/autolog.conf
    log "autolog configuration complete"
    echo -en "$OK Package configuration completed: autolog\n"
else
    retval=1
fi

# Return value
exit $retval

