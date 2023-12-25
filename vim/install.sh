#!/bin/sh

# Dependancies
DEPENDENCIES="vimrc"

# Load environment
. ./env.sh || exit 1

# Installing and configuring vim
if package_install vim; then
    start_doing "Configuring vim"
    cp -f vimrc /etc/vim/vimrc
    finished_doing "$OK" "Package configuration completed: vim"
else
    retval=1
fi

# Return value
exit $retval

