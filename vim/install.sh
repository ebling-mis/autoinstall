#!/bin/bash

# Dependancies
DEPENDENCIES="vimrc lustre.vim"

# Load environment
. env.sh || exit 1

# Installing and configuring vim
package-install vim
if [ $? -eq 0 ]; then
    echo -en "$UNKNOWN Configuring vim..."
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
    # Copy configuration files
    cp vimrc $VIMRC &> /dev/null
    # Syntax files
    cp lustre.vim $VIMRUNTIME/syntax/lustre.vim &> /dev/null
    if [ -f $VIMRUNTIME/syntax/lustre.vim ]; then
        sed -i "s/filetype=ada/filetype=lustre/g" $VIMRC
        log "new vim configuration files installed"
    else
        log "warning: missing lustre syntax file for vim"
    fi
    echo -en "\r$OK Package configuration completed: vim\n"
else
    retval=1
fi

# Return value
exit $retval

