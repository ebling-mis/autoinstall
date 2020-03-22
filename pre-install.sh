#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Checking prerequisites
check_dependancy bc
check_dependancy cat # in coreutils
check_dependancy sed
check_dependancy awk
check_dependancy grep
check_dependancy git
check_dependancy ping
check_dependancy /sbin/ip
check_dependancy lsb_release

# Checking log file
start_doing "Checking log file"
if ! [ -z $logfile ] && echo "" >> "$logfile" 2> /dev/null; then
    log "starting new installation (timestamp: $(date +"%s"))"
    finished_doing "$OK" "Log file checked"
else
    finished_doing "$FAIL" "Log file is not defined or you haven't enough permissions on it!"
    exit 1
fi

# Checking current user privileges
start_doing "Checking current user privileges"
if [ $(id -ru) -eq 0 ]; then
    log "installation launched as root"
    finished_doing "$OK" "Installation launched with root privileges"
else
    log "error: user $USER is not allowed to launch installation, aborting"
    finished_doing "$FAIL" "User $USER is not allowed to launch installation!"
    exit 1
fi

# Checking current directory
start_doing "Checking current directory"
if [ "$(pwd | cut -c1-6)" = "/root/" ]; then
    log "installation launched in $PWD"
    finished_doing "$OK" "Installation launched in /root directory"
else
    log "error: installation cannot be launched from $PWD, aborting"
    finished_doing "$FAIL" "Installation cannot be launched from $PWD, please use /root directory!"
    exit 1
fi

# Testing network connectivity (try to contact the default gateway)
start_doing "Testing network connectivity"
if ping -q -c 2 -w 2 `/sbin/ip r | grep default | head -n 1 | cut -d ' ' -f 3` > /dev/null 2>&1; then
    log "network is up"
    finished_doing "$OK" "Network is up"
else
    log "error: network is down, aborting installation"
    finished_doing "$FAIL" "Network is down, aborting installation!"
    exit 1
fi

# Testing internet connectivity
start_doing "Testing internet connectivity"
if ping -q -c 2 -w 2 8.8.8.8 > /dev/null 2>&1; then
    log "internet is up"
    finished_doing "$OK" "Internet is up"
else
    log "warning: no ping response from 8.8.8.8"
    if ping -q -c 2 -w 2 www.google.com > /dev/null 2>&1; then
        log "internet is up"
        finished_doing "$OK" "Internet is up"
    else
        log "warning: no ping response from www.google.fr"
        finished_doing "$WARN" "Could not connect to the internet! Maybe you are behind a proxy?"
        # Let the user define an HTTP proxy server
        PROXY=""
        max_retries=3
        last_status=1
        while [ $max_retries -gt 0 ] && [ $last_status -ne 0 ]; do
            printf "$REQ HTTP Proxy (http://[login:passwd@]8.8.8.8:88): "
            read PROXY
            log "user-defined proxy server: $PROXY"
            ip=$(echo $PROXY | sed -n 's#^http://\(.*@\)\?\([0-9]\{1,3\}\.[0-9]\{1,3\}.[0-9]\{1,3\}.[0-9]\{1,3\}\):[0-9]\{2,4\}$#\2#p')
            start_doing "Trying to contact ${ip}"
            if ping -q -c 2 -w 2 ${ip} > /dev/null 2>&1; then
                log "warning: proxy not responding, aborting"
                finished_doing "$WARN" "Proxy server ${ip} not responding!"
                max_retries=$(( $max_retries - 1 ))
                last_status=1
                continue
            fi
            export http_proxy=$PROXY
            if ping -q -c 2 -w 2 www.google.com > /dev/null 2>&1; then
                log "warning: proxy is responding, but no internet connection has been detected, aborting"
                finished_doing "$WARN" "Proxy server ${ip} responding, but no internet connection has been detected!"
                max_retries=$(( $max_retries - 1 ))
                last_status=1
                continue
            fi
            # At this point, we have an internet connection available
            log "proxy responding and internet connection successfully detected"
            finished_doing "$OK" "Internet is up"
            last_status=0
            break;
        done
        # Read last status
        if [ $last_status -ne 0 ]; then
            log "max_retries reached, aborting installation"
            finished_doing "$FAIL" "Aborting installation!"
            exit 1
        fi
    fi
fi

# Look for autoinstall updates
start_doing "Looking for autoinstall updates"
OLD_HEAD=$(git rev-parse HEAD)
if git pull > /dev/null 2>&1; then
    NEW_HEAD=$(git rev-parse HEAD)
    if [ "$OLD_HEAD" = "$NEW_HEAD" ]; then
        log "git repository already up-to-date"
        finished_doing "$OK" "No autoinstall update available"
    else
        log "git repository updated, exiting and prompting the user to relaunch autoinstall"
        finished_doing "$REQ" "I just upgraded to a new version, please relaunch me :)"
        exit 1
    fi
else
    log "error: failed to update git repository (unstaged local changes)"
    finished_doing "$FAIL" "Failed to update git repository!"
    exit 1
fi

# Identifying Linux distribution
start_doing "Identifiying Linux distribution"
distro=$(lsb_release -si | tr '[A-Z]' '[a-z]')
save_var LINUX_DISTR "$distro"
release=$(lsb_release -sc | tr '[A-Z]' '[a-z]')
save_var LINUX_DISTR_VERSION "$release"

# Checking compatibility with identified Linux distribution
if ! [ "$check_compatibility" = "false" ]; then
    # For now only Debian is supported
    if [ $LINUX_DISTR = "debian" ] || [ $LINUX_DISTR = "raspbian" ]; then
        log "Linux distribution detected: ${LINUX_DISTR}/${LINUX_DISTR_VERSION}"
        finished_doing "$OK" "Linux distribution detected: ${LINUX_DISTR}/${LINUX_DISTR_VERSION}"
    else
        log "error: unsupported Linux distribution: ${LINUX_DISTR}/${LINUX_DISTR_VERSION}"
        finished_doing "$FAIL" "Unsupported Linux distribution: ${LINUX_DISTR}/${LINUX_DISTR_VERSION}"
        exit 1
    fi
else
    log "warning: distribution check disabled in configuration file"
    finished_doing "$WARN" "Distribution check disabled in configuration file"
fi

# Asking for default network interface name
if [ ! "$1" = "--update" ]; then
    ifaces_all=$(ip -o link | grep -vi 'loopback' | sed 's#[0-9]\+: \(.*\): .*#\1#g')
    ifaces_up=$(ip -o link | grep -i 'state up' | grep -vi 'loopback' | sed 's#[0-9]\+: \(.*\): .*#\1#g')
    log "network interfaces found: $(echo $ifaces_all)"
    log "active network interfaces found: $(echo $ifaces_up)"
    required_var IFACE_WEB "WEB network interface name [$(echo $ifaces_all | sed 's? ?/?g')]"
fi

# Return value
exit $retval

