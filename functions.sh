#!/bin/false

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
log() {
    # Warning: log lines are formatted in adherence to vim syntax=messages
    logsource=$(basename "$(dirname "$0")")
    if [ "$logsource" = "." ]; then
        logsource=$(basename "$0")
        logsource=${logsource%%.*}
    fi
    logdate=$(LANG= date +"%b %e %T")
    printf "${logdate} $(hostname) ${logsource}: $1\n" >> "$logfile"
}
# Display the content of a temporary file in the log file
# $1: tmp file
logtmpfile() {
    if [ $(wc "$1" -c | cut -f 1 -d ' ') -eq 0 ]; then
        log "    <none>"
    else
        while IFS= read -r line; do
            log "    $line"
        done < "$1"
    fi
}

# Display lines to the terminal
# http://ascii-table.com/ansi-escape-sequences.php
start_doing() {
    printf "\033[s${UNKNOWN} ${1}..."
}
continue_doing() {
    printf "\033[u\033[K${UNKNOWN} ${1}..."
}
finished_doing() {
    printf "\033[u\033[K${1} ${2}\n"
}

###########################################################################
# INTER-SCRIPTS COMMUNICATION through .autoinstall.lock file

# Save a variable for another script
# $1: variable name
# $2: variable value
save_var() {
    if ! [ -f $SELF_CONF_FILE ]; then
        printf "#!/bin/false\n" > $SELF_CONF_FILE
    fi
    if ! grep -qi "$1" $SELF_CONF_FILE; then
        # Add the variable
        printf "${1}=\"${2}\"\n" >> $SELF_CONF_FILE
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
required_var() {
    buffer=""
    while eval "[ -z \"\$$1\" ]"; do
        printf "${REQ} $2: "
        [ "$3" = "--passwd" ] && stty -echo
        read buffer
        [ "$3" = "--passwd" ] && stty echo
        echo ""
        save_var $1 "$buffer"
    done
}

###########################################################################
# PACKAGE MANAGER INTERFACE

# Export this to avoid interactive prompts during package installation or
# update.
export DEBIAN_FRONTEND=noninteractive

check_dependancy() {
    if ! command -v $1 > /dev/null 2>&1; then
        finished_doing "$FAIL" "Missing dependancy: $1"
        exit 1
    fi
}
package_cache_clean() {
    # Empty the package manager cache, to avoid errors with large downloads
    apt-get -y autoclean > /dev/null 2>&1
    apt-get clean > /dev/null 2>&1
}
package_update() {
    apt-get -y update > /dev/null 2>&1
    apt-get -y autoremove > /dev/null 2>&1
}
package_upgrade() {
    log "packages update request"
    start_doing "Looking for package updates"
    package_update

    # Saving and formatting the package upgrades list into the log file
    TMP_FILE=$(mktemp)
    apt-get -s -y -V upgrade | grep '^ ' | sed -e 's/^ *//g' > $TMP_FILE
    nb_update=$(wc -l $TMP_FILE | cut -d ' ' -f 1)
    if [ $nb_update -gt 0 ]; then
        log "system updates available ($nb_update):"
        logtmpfile $TMP_FILE
        continue_doing "Downloading $nb_update package updates"

        # Download upgrades
        if apt-get -y -q upgrade --download-only > /dev/null 2>&1; then
            log "package updates download completed"
        else
            finished_doing "$FAIL" "Failed to download $nb_update package updates!"
            log "error: package updates download failed"
            return 1
        fi

        # Perform the upgrade
        continue_doing "Installing $nb_update package updates"
        if apt-get -y -V upgrade > /dev/null 2>&1; then
            log "system update successful"
            finished_doing "$OK" "System update complete"
        else
            log "error: apt-get upgrade failed for at least one update"
            finished_doing "$FAIL" "System update failed!"
            return 1
        fi
    else
        log "no package updates available"
        finished_doing "$OK" "No package update available, system is already up-to-date"
    fi
    rm $TMP_FILE

    return 0
}
package_install() {
    [ $# -gt 0 ] || return 1
    log "package installation request: $*"
    start_doing "Downloading $1"

    # Check if the required packages are know to apt
    for package in "$@"; do
        if ! apt-cache show $package > /dev/null 2>&1 || ! apt-get -y install $package --print-uris > /dev/null 2>&1; then
            log "error: no package with the name: $package"
            finished_doing "$FAIL" "No package with the name: $package (required by $1)"
            return 1
        fi
    done

    package_cache_clean

    # Check if there is enough disk space to download package and dependancies
    download_size=$(LANG= apt-get -y install $* --print-uris | grep "archives" | awk '{ print $4, $5 }')
    [ -z "$download_size" ] && download_size="0 B"
    reserved_download_size_kb=$(echo "scale=0;($(echo $download_size | sed 's#GB# * 1000 MB#; s#MB# * 1000 #; s#kB##; s#B# /1000#;'))*2.5/1" | bc)
    apt_cache_free_kb=$(df /var/cache/apt | grep '/' | awk '{ print $4 }')
    if [ $reserved_download_size_kb -gt $apt_cache_free_kb ]; then
        log "error: download of package $1 and dependancies require $reserved_download_size_kb kB, only $apt_cache_free_kb kB available in apt cache"
        finished_doing "$FAIL" "Not enough disk space to download package $1"
        return 1
    fi

    # Proceed with download
    continue_doing "Downloading $1 ($download_size)"
    if apt-get -y -q install $* --download-only > /dev/null 2>&1; then
        log "package download completed: $* ($download_size)"
    else
        log "error: package download failed: $* ($download_size)"
        return 1
    fi

    # Check if there is enough disk space to install package and dependancies
    install_size=$(LANG= apt-get -y install $* --print-uris | grep "disk space" | awk '{ print $4, $5 }')
    [ -z "$install_size" ] && install_size="0 B"
    reserved_install_size_kb=$(echo "scale=0;($(echo $install_size | sed 's#GB# * 1000 MB#; s#MB# * 1000 #; s#kB##; s#B# /1000#;'))*2.5/1" | bc)
    partition_free_kb=$(df /bin /usr /etc /lib | grep '/' | uniq | awk '{print $4 }' | sort | head -n 1)
    if [ $reserved_install_size_kb -gt $partition_free_kb ]; then
        log "error: installation of package $1 and dependancies require $reserved_install_size_kb kB, only $partition_free_kb kB safely available"
        finished_doing "$FAIL" "Not enough disk space to install package $1"
        return 1
    fi

    # Proceed with installation
    continue_doing "Installing package $1 ($install_size)"
    if apt-get -y -q install $* > /dev/null 2>&1; then
        log "package installation completed: $*"
        finished_doing "$OK" "Package installation completed: $1"
    else
        log "error: failed to install: $*"
        finished_doing "$FAIL" "Package installation failed: $1"
        return 1
    fi

    return 0
}
# $1: package human-readable name
# $2: .deb file
package_install_from_deb() {
    [ $# -gt 0 ] || return 1
    log "package installation request: $1 (from DEB file $2)"
    start_doing "Installing package $1"
    if dpkg -i $2 > /dev/null 2>&1 || apt-get install -y -f > /dev/null 2>&1; then
        log "package installation completed: $1"
        finished_doing "$OK" "Package installation completed: $1"
    else
        log "error: failed to install: $1"
        finished_doing "$FAIL" "Package installation failed: $1"
        return 1
    fi

    return 0
}
package_remove() {
    [ $# -eq 0 ] && return 0 # exit immediately if nothing to purge
    log "package removal request: $*"
    start_doing "Removing $1"

    # Check if the required packages are know to apt
    for package in "$@"; do
        if ! apt-cache show $package > /dev/null 2>&1; then
            log "warning: no package with the name: $package"
            finished_doing "$WARN" "No package with the name: $package"
        fi
    done

    # Proceed with uninstallation
    if apt-get -y -q purge $* > /dev/null 2>&1; then
        apt-get -y autoremove > /dev/null 2>&1 # Purge dependancies
        log "package removal completed: $*"
        finished_doing "$OK" "Package removal completed: $1"
        return 0
    else
        log "error: failed to remove: $*"
        finished_doing "$FAIL" "Package removal failed: $1"
        return 1
    fi
}

package_install_from_snap() {
    [ $# -gt 0 ] || return 1
    log "package installation request: $1 (from snap)"
    start_doing "Installing package $1"
    if snap install $1 > /dev/null 2>&1; then
        log "package installation completed: $1"
        finished_doing "$OK" "Package installation completed: $1"
    else
        log "error: failed to install: $1"
        finished_doing "$FAIL" "Package installation failed: $1"
        return 1
    fi

    return 0
}
