#!/bin/bash

# Dependancies
DEPENDENCIES="gitconfig"

# Load environment
. env.sh || exit 1

# We update this repository
echo -en "$UNKNOWN Updating the Git repository..."
git pull &> /dev/null # no rebase on default branch
echo -en "\r$OK Git repository successfully updated\n"

# Reconfiguring git
echo -en "$UNKNOWN Updating git configuration..."
if ! diff gitconfig /etc/gitconfig &> /dev/null; then
    cp gitconfig /etc/gitconfig
    log "git configuration updated"
    echo -en "\r$OK Configuration updated: git   \n"
else
    log "git configuration up-to-date, nothing to do"
    echo -en "\r$OK Nothing to do for: git       \n"
fi

# Return value
exit $retval

