############################################
#          Functions declarations          #
############################################

# These functions are used by the autoinstall scripts and should NOT be changed
# by the user. Their behaviour can indeed be changed by setting up the
# variables in the "vars.sh" file.


# Log function
# $1: log message
function log {
    # Warning: log lines are formatted in adherence to vim syntax=messages
    local logsource=$(basename "$(dirname "$0")")
    if [ "$logsource" = "." ]; then
        local logsource=$(basename "$0")
        local logsource=${logsource%%.*}
    fi
    local old_LANG=$LANG
    LANG=en_US.UTF-8
    local logdate=$(date +"%b %e %T")
    LANG=$old_LANG
    echo -en "${logdate} ${HOSTNAME^^} ${logsource}: $1\n" >> $AUTOINSTALL_LOG_FILE
}
# Display the content of a temporary file in the log file
# $1: tmp file
function logtmpfile {
    if [ $(wc "$1" -c | cut -f 1 -d ' ') -eq 0 ]; then
        log "    <none>"
    else
        local old_IFS=$IFS
        IFS=$'\n'
        for line in $(cat $1)
        do
            log "    $line"
        done
        IFS=$old_IFS
    fi
}

# Check if a variable is defined in vars.sh, and if not, prompt the user
# $1: variable name
# $2: prompt message (what is displayed to the user)
# $3 = --passwd if password prompt
function required-var {
    local buffer=""
    while eval "[ -z \"\$$1\" ]"; do
        echo -en "$REQ $2: "
        if [ "$3" = "--passwd" ]; then
            read -s buffer
            echo -en "\n" # because of read -s option
        else
            read buffer
        fi
        sed -i -e 's/^'"$1"'="\(.*\)"/'"$1"'="'"$buffer"'"/g' $ROOT/vars.sh
        . $ROOT/vars.sh || exit 1
    done
}

# Functions related to the package manager
function package-cache-clean {
    # Empty the package manager cache, to avoid errors with large downloads
    apt-get -y autoclean &> /dev/null
    apt-get clean &> /dev/null
}
function package-update {
    return `apt-get -y update &> /dev/null`
}
function package-upgrade {
    apt-get -y autoremove &> /dev/null
    return `apt-get -y upgrade &> /dev/null`
}
function package-install {
    [ $# -gt 0 ] || return 1
    echo -en "$UNKNOWN Installing $1..."
    if ! apt-cache show $* &> /dev/null; then
        log "error: no package with the name: $*"
        echo -en "\r$FAIL No package with the name: $1\n"
        return 1
    fi
    package-cache-clean
    if apt-get -y -q install $* &> /dev/null; then
        log "installation successful: $*"
        echo -en "\r$OK Installation completed: $1\n"
        return 0
    else
        log "error: failed to install: $*"
        echo -en "\r$FAIL Failed to install: $1\n"
        return 1
    fi
}
function package-remove {
    [ $# -eq 0 ] && return 0 # exit immediately if nothing to purge
    [ $# -gt 0 ] || return 1
    echo -en "$UNKNOWN Removing $1..."
    if ! apt-cache show $* &> /dev/null; then
        log "error: no package with the name: $*"
        echo -en "\r$FAIL No package with the name: $1\n"
        return 1
    fi
    if apt-get -y -q purge $* &> /dev/null; then
        apt-get -y autoremove &> /dev/null # Purge dependancies
        log "purge successful: $*"
        echo -en "\r$OK Remove completed: $1\n"
        return 0
    else
        log "error: failed to purge: $*"
        echo -en "\r$FAIL Failed to remove: $1\n"
        return 1
    fi
}

