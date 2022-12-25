#!/bin/sh

# Dependancies
DEPENDENCIES="vimrc"

# Load environment
. ./env.sh || exit 1

# Installing and configuring vim
if package_install vim; then
    start_doing "Configuring vim"
    # Retrieve value of $VIM and $VIMRUNTIME variables
    # http://vim.wikia.com/wiki/Find_VIMRUNTIME_in_a_bash_script
    VIM=`vim -e -T dumb --cmd 'exe "set t_cm=\<C-M>"|echo $VIM|quit' | tr -d '\015' `
    VIMRUNTIME=`vim -e -T dumb --cmd 'exe "set t_cm=\<C-M>"|echo $VIMRUNTIME|quit' | tr -d '\015' `
    # Determine location of the system vimrc file
    VIMRC="$VIM/vimrc"
    if [ -h $VIMRC ]; then
        # Follow symlink
        VIMRC=$(file $VIMRC | awk '{print $5}')
    fi
    # Copy configuration files
    cp -f vimrc $VIMRC

    finished_doing "$OK" "Package configuration completed: vim"
else
    retval=1
fi

# Return value
exit $retval

