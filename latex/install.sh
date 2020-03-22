#!/bin/sh

# Dependancies
DEPENDENCIES="texstudio.ini"

# Load environment
. ./env.sh || exit 1

# Installing LaTeX suite (minimal, then full)
package_install texlive texlive-lang-french texlive-latex-extra || retval=1
package_install texlive-full texlive-extra-utils || retval=1

# Installing TeXStudio
package_install texstudio || retval=1
# Copying configuration to /home/
start_doing "Configuring texstudio for users"
rm -rf /home/lost+found/
for user in `ls /home`; do
    mkdir -p /home/$user/.config/texstudio
    cp texstudio.ini /home/$user/.config/texstudio/texstudio.ini
    chown -R $user:$user /home/$user/.config
    chmod 750 /home/$user/.config/texstudio/texstudio.ini
    log "copied texstudio.ini to /home/$user/.config/texstudio/"
done
finished_doing "$OK" "User configuration for texstudio installed"

# Installing Dia
package_install dia || retval=1

# Installing GNUPlot
package_install gnuplot || retval=1

# Installing Poppler utils
package_install poppler-utils || retval=1

# Installing LaTeX plugins
package_install vim-latexsuite || retval=1

# Return value
exit $retval

