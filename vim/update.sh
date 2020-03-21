#!/bin/bash

# Dependancies
DEPENDENCIES="vimrc lustre.vim"

# Load environment
. env.sh || exit 1

# Reconfiguring vim
start_doing "Updating vim configuration"
if [ -x /usr/bin/vim ]; then
    # Export vim $VIM and $VIMRUNTIME variables
    # http://vim.wikia.com/wiki/Find_VIMRUNTIME_in_a_bash_script
    VIM=`vim -e -T dumb --cmd 'exe "set t_cm=\<C-M>"|echo $VIM|quit' | tr -d '\015' `
    VIMRUNTIME=`vim -e -T dumb --cmd 'exe "set t_cm=\<C-M>"|echo $VIMRUNTIME|quit' | tr -d '\015' `
    # Determine location of the system vimrc file
    VIMRC="$VIM/vimrc"
    if [ -h $VIMRC ]; then
        # Follow symlink
        VIMRC=$(file $VIMRC | awk '{print $5}')
    fi
    # Update config files if needed
    if ! diff vimrc $VIMRC &> /dev/null; then
        cp vimrc $VIMRC &> /dev/null
        # Syntax files
        cp lustre.vim $VIMRUNTIME/syntax/lustre.vim &> /dev/null
        if [ -f $VIMRUNTIME/syntax/lustre.vim ]; then
            sed -i "s/filetype=ada/filetype=lustre/g" $VIMRC
            log "new vim configuration files installed"
        else
            log "warning: missing lustre syntax file for vim"
        fi
        finished_doing "$OK" "Configuration updated: vim"
    else
        log "vim configuration up-to-date, nothing to do"
        finished_doing "$OK" "Nothing to do for: vim"
    fi
else
    log "error: vim is not installed on this system"
    finished_doing "$FAIL" "vim is not installed on this system!"
    retval=1
fi

# Return value
exit $retval

