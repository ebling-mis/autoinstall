#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing Java Runtime Environment
LATEST_JRE=$(apt-cache search -n ^openjdk-.*-jre$ | sort -V | tail -n 1 | awk '{print $1}')
LATEST_JRE_VERSION=$(echo $LATEST_JRE | sed -e 's/^openjdk-\([0-9]\+\)-jre$/\1/')
if package-install $LATEST_JRE; then
    echo -en "$UNKNOWN Configuring $LATEST_JRE..."
    # List available options and select the latest
    JRE_ALTERNATIVE=$(update-java-alternatives -l | grep java-1.$LATEST_JRE_VERSION | awk '{print $1}')
    if update-java-alternatives -s $JRE_ALTERNATIVE &> /dev/null; then
        log "successfully configured $LATEST_JRE"
        echo -en "\r$OK Package configuration completed: $LATEST_JRE\n"
    else
        log "error: failed to configure $LATEST_JRE (update-java-alternatives failed)"
        echo -en "\r$FAIL Failed to configure $LATEST_JRE\n"
        retval=1
    fi
else
    retval=1
fi

## TODO: install Java Development Kit (for programmers)? => openjdk-*-jdk

# Return value
exit $retval

