#############################################
#          Autoinstall environment          #
#############################################

# This bash file loads the user variables and functions needed to run the
# autoinstall scripts and execute some target-independant code. It should NOT
# be edited by the normal user.


# Load user-defined variables and functions (after the variables)
. vars.sh || exit 1
. functions.sh || exit 1


# Colors variables
UNKNOWN="[    ]"
OK="[ \033[0;32mOK\033[0m ]"
WARN="[\033[0;33mWARN\033[0m]"
FAIL="[\033[0;31mFAIL\033[0m]"
REQ="[\033[0;35mREQ.\033[0m]"
INFO="[\033[0;36mINFO\033[0m]"

# Return value
retval=0


# We change directory
ROOT=$PWD
cd "$(dirname "$0")" || exit 1

# We check that all the dependancies are available in the script directory
for file in $DEPENDENCIES
do
    if ! [ -f $file ]; then
        log "error: missing file $file"
        echo -en "$FAIL Missing file $file!\n"
        exit 1
    fi
done

