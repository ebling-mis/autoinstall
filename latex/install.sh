#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Checking aptitude cache space available
echo -en "$UNKNOWN Checking aptitude cache..."
package-cache-clean
VARFREE=$(df /var/cache | grep / | sed 's?[a-z0-9/]* *[0-9]* *[0-9]* *\([0-9]*\) *[0-9]*% *[a-z/]*?\1?g')
if [ $VARFREE -ge 2097152 ]; then
    log "enough free space on /var/cache, proceeding with GNOME installation"
    echo -en "\r$OK Aptitude cache successfully checked\n"
else
    log "error: not enough free space on /var/cache, 2GB are required at least, aborting LaTeX installation"
    echo -en "\r$FAIL Not enough free space in aptitude cache, aborting LaTeX installation!\n"
    exit 1
fi

# Installing minimal LaTeX
package-install texlive texlive-lang-french texlive-latex-extra
[ $? -eq 0 ] || retval=1

# Installing Gummi
package-install gummi
[ $? -eq 0 ] || retval=1

# Installing Dia
package-install dia
[ $? -eq 0 ] || retval=1

# Installing PDF Split & Merge
package-install pdfsam
[ $? -eq 0 ] || retval=1

# Installing LaTeX plugins
package-install gedit-latex-plugin
[ $? -eq 0 ] || retval=1
package-install vim-latexsuite
[ $? -eq 0 ] || retval=1

# Trying to install TeXLive full
ROOTFREE=$(df / | grep / | sed -e 's?[a-z0-9/]* *[0-9]* *[0-9]* *\([0-9]*\) *[0-9]*% *[a-z/]*?\1?g')
if [ $ROOTFREE -ge 2097152 ]; then
    package-install texlive-full texlive-extra-utils
    [ $? -eq 0 ] || retval=1
else
    log "error: not enough free space on your system, skipping texlive-full installation"
    echo -en "$FAIL Not enough free disk space to install full TeXLive!\n"
    retval=1
fi

# Return value
exit $retval

