#!/bin/bash

# Dependancies
DEPENDENCIES="gnomeconfig.sh"

# Load environment
. env.sh || exit 1

# Update ATOM text editor
echo -en "$UNKNOWN Looking for Atom updates..."
CURRENT_VERSION=$(atom -v | grep -i atom | awk '{print $3 }')
LATEST_VERSION=$(LANG= wget -O /dev/null https://github.com/atom/atom/releases/latest 2>&1 | grep '^Location' | awk '{print $2}' | sed 's#.*/tag/v\(.*\)$#\1#g')
if [ $CURRENT_VERSION != $LATEST_VERSION ]; then
    echo -en "\r$UNKNOWN Upgrading Atom ($CURRENT_VERSION -> $LATEST_VERSION)..."
    if wget -O atom-amd64.deb https://atom.io/download/deb &> /dev/null && dpkg --install atom-amd64.deb &> /dev/null; then
        echo -en "\r$OK Upgrade complete: Atom ($LATEST_VERSION)                  \n"
    else
        echo -en "\r$WARN Failed to upgrade: Atom                                 \n"
    fi
    rm -f atom-amd64.deb
else
    echo -en "\r$OK No Atom update available                                       \n"
fi

# Return value
exit $retval

