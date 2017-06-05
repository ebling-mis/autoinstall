#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Checking prerequisites
check-dependancy echo
check-dependancy bc
check-dependancy git
check-dependancy sed
check-dependancy awk
check-dependancy grep
check-dependancy cat
check-dependancy ping
check-dependancy /sbin/ip

# Checking log file
echo -en "$UNKNOWN Checking log file..."
if ! [ -z $logfile ] && echo "" >> "$logfile" &> /dev/null; then
    log "starting new installation (timestamp: $(date +"%s"))"
    echo -en "\r$OK Log file checked      \n"
else
    echo -en "\r$FAIL Log file is not defined or you haven't enough permissions on it!\n"
    exit 1
fi

# Checking current user privileges
echo -en "$UNKNOWN Checking current user privileges..."
if [ $UID -eq 0 ]; then
    log "installation launched as root"
    echo -en "\r$OK Installation launched with root privileges\n"
else
    log "error: user $USER is not allowed to launch installation, aborting"
    echo -en "\r$FAIL User $USER is not allowed to launch installation!\n"
    exit 1
fi

# Checking current directory
echo -en "$UNKNOWN Checking current directory..."
if [ ${PWD:0:5} = "/root" ]; then
    log "installation launched in $PWD"
    echo -en "\r$OK Installation launched in /root directory\n"
else
    log "error: installation cannot be launched from $PWD, aborting"
    echo -en "\r$FAIL Installation cannot be launched from $PWD, please use /root directory!\n"
    exit 1
fi

# Testing network connectivity (try to contact the default gateway)
echo -en "$UNKNOWN Testing network connectivity..."
if ping -q -c 2 -w 2 `/sbin/ip r | grep default | head -n 1 | cut -d ' ' -f 3` &> /dev/null; then
    log "network is up"
    echo -en "\r$OK Network is up                     \n"
else
    log "error: network is down, aborting installation"
    echo -en "\r$FAIL Network is down, aborting installation!\n"
    exit 1
fi

# Testing internet connectivity
echo -en "$UNKNOWN Testing internet connectivity..."
if ping -q -c 2 -w 2 8.8.8.8 &> /dev/null; then
    log "internet is up"
    echo -en "\r$OK Internet is up                     \n"
else
    log "warning: no ping response from 8.8.8.8"
    if ping -q -c 2 -w 2 www.google.com &> /dev/null; then
        log "internet is up"
        echo -en "\r$OK Internet is up                     \n"
    else
        log "warning: no ping response from www.google.fr"
        echo -en "\r$WARN Could not connect to the internet! Maybe you are behind a proxy?\n"
        # Let the user define an HTTP proxy server
        PROXY=""
        max_retries=3
        last_status=1
        while [ $max_retries -gt 0 ] && [ $last_status -ne 0 ]; do
            echo -en "$REQ HTTP Proxy (http://[login:passwd@]8.8.8.8:88): "
            read PROXY
            log "user-defined proxy server: $PROXY"
            ip=$(echo $PROXY | sed -n 's#^http://\(.*@\)\?\([0-9]\{1,3\}\.[0-9]\{1,3\}.[0-9]\{1,3\}.[0-9]\{1,3\}\):[0-9]\{2,4\}$#\2#p')
            echo -en "$UNKNOWN Trying to contact ${ip}..."
            if ping -q -c 2 -w 2 ${ip} &> /dev/null; then
                log "warning: proxy not responding, aborting"
                echo -en "\r$WARN Proxy server ${ip} not responding!\n"
                max_retries=$(( $max_retries - 1 ))
                last_status=1
                continue
            fi
            export http_proxy=$PROXY
            if ping -q -c 2 -w 2 www.google.com &> /dev/null; then
                log "warning: proxy is responding, but no internet connection has been detected, aborting"
                echo -en "\r$WARN Proxy server ${ip} responding, but no internet connection has been detected!\n"
                max_retries=$(( $max_retries - 1 ))
                last_status=1
                continue
            fi
            # At this point, we have an internet connection available
            log "proxy responding and internet connection successfully detected"
            echo -en "$OK Internet is up\n"
            last_status=0
            break;
        done
        # Read last status
        if [ $last_status -ne 0 ]; then
            log "max_retries reached, aborting installation"
            echo -en "$FAIL Aborting installation!\n"
            exit 1
        fi
    fi
fi

# Look for autoinstall updates
echo -en "$UNKNOWN Looking for autoinstall updates..."
OLD_HEAD=$(git rev-parse HEAD)
if git pull &> /dev/null; then
    NEW_HEAD=$(git rev-parse HEAD)
    if [ "$OLD_HEAD" = "$NEW_HEAD" ]; then
        log "git repository already up-to-date"
        echo -en "\r$OK No autoinstall update available       \n"
    else
        log "git repository updated, exiting and prompting the user to relaunch autoinstall"
        echo -en "\r$REQ I just upgraded to a new version, please relaunch me :)\n"
        exit 1
    fi
else
    log "error: failed to update git repository (unstaged local changes)"
    echo -en "\r$FAIL Failed to update git repository ! \n"
    exit 1
fi

# Identifying Linux distribution
echo -en "$UNKNOWN Identifiying Linux distribution..."
distro=$(cat /etc/issue | head -n 1 | cut -d ' ' -f 1)
save-var LINUX_DISTR "${distro,,}"
# extracting debian version
if [ $LINUX_DISTR = "debian" ] || [ $LINUX_DISTR = "raspbian" ]; then
    if grep -qi "8" /etc/issue || grep -qi "jessie" /etc/issue; then
        save-var LINUX_DISTR_VERSION "jessie"
    elif grep -qi "9" /etc/issue || grep -qi "stretch" /etc/issue; then
        save-var LINUX_DISTR_VERSION "stretch"
    fi
fi
if ! [ "$check_compatibility" = "false" ]; then
    # For now only Debian is supported
    if [ $LINUX_DISTR = "debian" ] || [ $LINUX_DISTR = "raspbian" ]; then
        log "Linux distribution detected: ${LINUX_DISTR} ${LINUX_DISTR_VERSION}"
        echo -en "\r$OK Linux distribution detected: ${LINUX_DISTR} ${LINUX_DISTR_VERSION}\n"
    else
        log "error: unsupported Linux distribution: ${LINUX_DISTR} ${LINUX_DISTR_VERSION}"
        echo -en "\r$FAIL Unsupported Linux distribution: ${LINUX_DISTR} ${LINUX_DISTR_VERSION}!\n"
        exit 1
    fi
else
    log "warning: distribution check disabled in configuration file"
    echo -en "\r$WARN Distribution check disabled in configuration file\n"
fi

# Asking for default network interface name
if [ ! "$1" = "--update" ]; then
    ifaces_all=$(ip -o link | grep -vi 'loopback' | sed 's#[0-9]\+: \(.*\): .*#\1#g')
    ifaces_up=$(ip -o link | grep -i 'state up' | grep -vi 'loopback' | sed 's#[0-9]\+: \(.*\): .*#\1#g')
    log "network interfaces found: $(echo $ifaces_all)"
    log "active network interfaces found: $(echo $ifaces_up)"
    required-var IFACE_WEB "WEB network interface name [$(echo $ifaces_all | sed 's? ?/?g')]"
fi

# Return value
exit $retval

