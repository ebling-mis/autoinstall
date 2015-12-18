#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing Java 1.7 Runtime-Environment
# We don't upgrade to Java 1.8 because of compatibility problems with icedtea-plugin under Debian Jessie
package-install openjdk-7-jre
if [ $? -eq 0 ]; then
    echo -en "$UNKNOWN Configuring openjdk-7-jre..."
    # Use 'update-java-alternatives -l' to show the list of options
    if update-java-alternatives -s java-1.7.0-openjdk-amd64 &> /dev/null; then
        log "successfully configured openjdk-1.7-jre"
        echo -en "\r$OK Configuration complete: openjdk-7-jre\n"
    else
        log "error: failed to configure openjdk-1.7-jre (update-java-alternatives failed)"
        echo -en "\r$FAIL Failed to configure openjdk-1.7-jre\n"
        retval=1
    fi
else
    retval=1
fi

## TODO: install Java Development Kit (for programmers)? => openjdk-*-jdk

# Return value
exit $retval

