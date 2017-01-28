###########################################################################
#                          FUNCTIONS DECLARATIONS                         #
###########################################################################

# These functions are used by the autoinstall scripts and should NOT be
# changed by the user. Their behaviour can indeed be changed by editing
# configuration file 'autoinstall.conf'


###########################################################################
# LOGGING

# Simple log function
# $1: log message
function log {
    # Warning: log lines are formatted in adherence to vim syntax=messages
    local logsource=$(basename "$(dirname "$0")")
    if [ "$logsource" = "." ]; then
        local logsource=$(basename "$0")
        local logsource=${logsource%%.*}
    fi
    local logdate=$(LANG= date +"%b %e %T")
    echo -en "${logdate} ${HOSTNAME^^} ${logsource}: $1\n" >> "$logfile"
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

###########################################################################
# INTER-SCRIPTS COMMUNICATION through .autoinstall.lock file

# Save a variable for another script
# $1: variable name
# $2: variable value
function save-var {
    if ! [ -f $SELF_CONF_FILE ] || ! grep -qi "$1" $SELF_CONF_FILE; then
        # Add the variable
        echo -en "${1}=\"${2}\"\n" >> $SELF_CONF_FILE
    else
        # Modify the value of the variable
        sed -i -e 's/^\('"$1"'=.*\)$/'"$1"'="'"$2"'"/g' $SELF_CONF_FILE
    fi
    . $SELF_CONF_FILE || exit 1
}
# Check if a variable is defined in .autoinstall.lock, and if not, prompt
# the user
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
        save-var $1 "$buffer"
    done
}

###########################################################################
# PACKAGE MANAGER INTERFACE

function check-dependancy {
    if ! which $1 &> /dev/null; then
        echo -en "$FAIL Missing dependancy: $1\n"
        exit 1
    fi
}
function package-cache-clean {
    # Empty the package manager cache, to avoid errors with large downloads
    apt-get -y autoclean &> /dev/null
    apt-get clean &> /dev/null
}
function package-upgrade {
    log "packages update request"
    echo -en "$UNKNOWN Looking for package updates..."
    apt-get -y update &> /dev/null
    apt-get -y autoremove &> /dev/null

    # Saving and formatting the package upgrades list into the log file
    local TMP_FILE=$(mktemp)
    apt-get -s -y -V upgrade | grep '^ ' | sed -e 's/^ *//g' > $TMP_FILE
    local nb_update=$(wc -l $TMP_FILE | cut -d ' ' -f 1)
    if [ $nb_update -gt 0 ]; then
        log "system updates available ($nb_update):"
        logtmpfile $TMP_FILE
        echo -en "\r$UNKNOWN Downloading $nb_update package updates..."

        # Check disk space for download
        local download_size=$(LANG= apt-get -y upgrade --print-uris | grep "archives" | awk '{ print $4, $5 }')
        [ -z "$download_size" ] && local download_size="0 B"
        local reserved_download_size_kb=$(echo "scale=0;($(echo $download_size | sed 's#GB# * 1000 MB#; s#MB# * 1000 #; s#kB##; s#B# /1000#;'))*2.5/1" | bc)
        local apt_cache_free_kb=$(df /var/cache/apt | grep '/' | awk '{ print $4 }')
        if [ $reserved_download_size_kb -gt $apt_cache_free_kb ]; then
            log "error: package upgrade require $reserved_download_size_kb kB, only $apt_cache_free_kb kB available in apt cache"
            echo -en "\r$FAIL Not enough disk space to download package updates\n"
            return 1
        fi

        # Download upgrades
        echo -en "\r$UNKNOWN Downloading $nb_update package updates ($download_size)..."
        if apt-get -y -q upgrade --download-only &> /dev/null; then
            log "package updates download completed ($download_size)"
        else
            log "error: package updates download failed ($download_size)"
            return 1
        fi

        # Check if there is enough disk space to install updates
        local install_size=$(LANG= apt-get -y upgrade --print-uris | grep "disk space" | awk '{ print $4, $5 }')
        [ -z "$install_size" ] && local install_size="0 B"
        local reserved_install_size_kb=$(echo "scale=0;($(echo $install_size | sed 's#GB# * 1000 MB#; s#MB# * 1000 #; s#kB##; s#B# /1000#;'))*2.5/1" | bc)
        local partition_free_kb=$(df /bin /usr /etc /lib | grep '/' | uniq | awk '{print $4 }' | sort | head -n 1)
        if [ $reserved_install_size_kb -gt $partition_free_kb ]; then
            log "error: package upgrade require $reserved_install_size_kb kB, only $partition_free_kb kB safely available"
            echo -en "\r$FAIL Not enough disk space to install package updates\n"
            return 1
        fi

        # Perform the upgrade
        echo -en "\r$UNKNOWN Installing $nb_update package updates ($install_size)...    "
        if apt-get -y upgrade &> /dev/null; then
            log "system update successful"
            echo -en "\r$OK System update complete                                       \n"
        else
            log "error: apt-get upgrade failed for at least one update"
            echo -en "\r$FAIL System update failed!                                      \n"
            return 1
        fi
    else
        log "no package updates available"
        echo -en "\r$OK No package update available, system is already up-to-date        \n"
    fi
    rm $TMP_FILE

    return 0
}
function package-install {
    [ $# -gt 0 ] || return 1
    log "package installation request: $*"
    echo -en "$UNKNOWN Downloading $1..."

    # Check if the required packages are know to apt
    for package in "$@"; do
        if ! apt-cache show $package &> /dev/null; then
            log "error: no package with the name: $package"
            echo -en "\r$FAIL No package with the name: $package (required by $1)\n"
            return 1
        fi
    done

    package-cache-clean

    # Check if there is enough disk space to download package and dependancies
    local download_size=$(LANG= apt-get -y install $* --print-uris | grep "archives" | awk '{ print $4, $5 }')
    [ -z "$download_size" ] && local download_size="0 B"
    local reserved_download_size_kb=$(echo "scale=0;($(echo $download_size | sed 's#GB# * 1000 MB#; s#MB# * 1000 #; s#kB##; s#B# /1000#;'))*2.5/1" | bc)
    local apt_cache_free_kb=$(df /var/cache/apt | grep '/' | awk '{ print $4 }')
    if [ $reserved_download_size_kb -gt $apt_cache_free_kb ]; then
        log "error: download of package $1 and dependancies require $reserved_download_size_kb kB, only $apt_cache_free_kb kB available in apt cache"
        echo -en "\r$FAIL Not enough disk space to download package $1\n"
        return 1
    fi

    # Proceed with download
    echo -en "\r$UNKNOWN Downloading $1 ($download_size)..."
    if apt-get -y -q install $* --download-only &> /dev/null; then
        log "package download completed: $* ($download_size)"
    else
        log "error: package download failed: $* ($download_size)"
        return 1
    fi

    # Check if there is enough disk space to install package and dependancies
    local install_size=$(LANG= apt-get -y install $* --print-uris | grep "disk space" | awk '{ print $4, $5 }')
    [ -z "$install_size" ] && local install_size="0 B"
    local reserved_install_size_kb=$(echo "scale=0;($(echo $install_size | sed 's#GB# * 1000 MB#; s#MB# * 1000 #; s#kB##; s#B# /1000#;'))*2.5/1" | bc)
    local partition_free_kb=$(df /bin /usr /etc /lib | grep '/' | uniq | awk '{print $4 }' | sort | head -n 1)
    if [ $reserved_install_size_kb -gt $partition_free_kb ]; then
        log "error: installation of package $1 and dependancies require $reserved_install_size_kb kB, only $partition_free_kb kB safely available"
        echo -en "\r$FAIL Not enough disk space to install package $1\n"
        return 1
    fi

    # Proceed with installation
    echo -en "\r$UNKNOWN Installing package $1 ($install_size)..."
    if apt-get -y -q install $* &> /dev/null; then
        log "package installation completed: $*"
        echo -en "\r$OK Package installation completed: $1\n"
    else
        log "error: failed to install: $*"
        echo -en "\r$FAIL Package installation failed: $1\n"
        return 1
    fi

    return 0
}
function package-remove {
    [ $# -eq 0 ] && return 0 # exit immediately if nothing to purge
    log "package removal request: $*"
    echo -en "$UNKNOWN Removing $1..."

    # Check if the required packages are know to apt
    for package in "$@"; do
        if ! apt-cache show $package &> /dev/null; then
            log "error: no package with the name: $package"
            echo -en "\r$FAIL No package with the name: $package\n"
            return 1
        fi
    done

    # Proceed with uninstallation
    if apt-get -y -q purge $* &> /dev/null; then
        apt-get -y autoremove &> /dev/null # Purge dependancies
        log "package removal completed: $*"
        echo -en "\r$OK Package removal completed: $1\n"
        return 0
    else
        log "error: failed to remove: $*"
        echo -en "\r$FAIL Package removal failed: $1\n"
        return 1
    fi
}

