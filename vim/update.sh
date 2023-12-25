#!/bin/sh

# Dependancies
DEPENDENCIES="vimrc"

# Load environment
. ./env.sh || exit 1

# Reconfiguring vim
if [ -x /usr/bin/vim ]; then
    start_doing "Updating vim configuration"
    cp -f vimrc /etc/vim/vimrc
    finished_doing "$OK" "Configuration updated: vim"
else
    log "warning: vim is not installed on this system"
    finished_doing "$WARN" "vim is not installed on this system!"
fi

# Return value
exit $retval

