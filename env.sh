#!/bin/false

#############################################
#          Autoinstall environment          #
#############################################

AUTOINSTALL_ROOT=$PWD

# This shell script loads the user variables and functions needed to run the
# autoinstall scripts and execute some target-independant code. It should NOT
# be edited by the normal user.

USER_CONF_FILE="$AUTOINSTALL_ROOT/autoinstall.conf" # must be consistent with name in Makefile
SELF_CONF_FILE="$AUTOINSTALL_ROOT/.autoinstall.lock"

# Load configuration
. $USER_CONF_FILE || exit 1
. $AUTOINSTALL_ROOT/functions.sh || exit 1
[ -f $SELF_CONF_FILE ] && . $SELF_CONF_FILE

# Colors variables
UNKNOWN="[    ]"
OK="[ \033[0;32mOK\033[0m ]"
WARN="[\033[0;33mWARN\033[0m]"
FAIL="[\033[0;31mFAIL\033[0m]"
REQ="[\033[0;35mREQ.\033[0m]"
INFO="[\033[0;36mINFO\033[0m]"

# Return value
retval=0

export PATH=/sbin:/usr/sbin:/usr/local/sbin:$PATH

# We change directory so the script may assume it is executed from its
# own directory
cd "$(dirname "$0")" || exit 1

# We check that all the dependancies are available in the script directory
for file in $DEPENDENCIES; do
    if ! [ -f $file ]; then
        log "error: missing file $file"
        finished_doing "$FAIL" "Missing file $file!"
        exit 1
    fi
done

