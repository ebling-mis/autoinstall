#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing Java 1.8 Runtime-Environment
package-install openjdk-8-jre
if [ $? -eq 0 ]; then
    echo -en "$UNKNOWN Configuring openjdk-8-jre..."
    # List options available and select openjdk 1.8.0
    JDK_ALTERNATIVE=$(update-java-alternatives -l | grep java-1.8.0 | cut -d ' ' -f 1)
    if update-java-alternatives -s $JDK_ALTERNATIVE &> /dev/null; then
        log "successfully configured openjdk-1.8-jre"
        echo -en "\r$OK Package configuration completed: openjdk-8-jre\n"
    else
        log "error: failed to configure openjdk-1.8-jre (update-java-alternatives failed)"
        echo -en "\r$FAIL Failed to configure openjdk-1.8-jre\n"
        retval=1
    fi
else
    retval=1
fi

## TODO: install Java Development Kit (for programmers)? => openjdk-*-jdk

# Return value
exit $retval

