#!/bin/bash

# Dependancies
DEPENDENCIES="texstudio.ini"

# Load environment
. env.sh || exit 1

# Installing LaTeX suite (minimal, then full)
package-install texlive texlive-lang-french texlive-latex-extra || retval=1
package-install texlive-full texlive-extra-utils || retval=1

# Installing TeXStudio
package-install texstudio || retval=1
# Copying configuration to /home/
echo -en "$UNKNOWN Configuring texstudio for users..."
rm -Rf /home/lost+found/ &> /dev/null
for user in `ls /home`; do
    mkdir -p /home/$user/.config/texstudio
    cp texstudio.ini /home/$user/.config/texstudio/texstudio.ini
    chown $user:$user /home/$user/.config/texstudio/texstudio.ini
    chmod 750 /home/$user/.config/texstudio/texstudio.ini
    log "copied texstudio.ini to /home/$user/.config/texstudio/"
done
echo -en "\r$OK User configuration for texstudio installed    \n"

# Installing Dia
package-install dia || retval=1

# Installing PDF Split & Merge
package-install pdfsam || retval=1

# Installing Poppler utils
package-install poppler-utils || retval=1

# Installing LaTeX plugins
package-install gedit-latex-plugin || retval=1
package-install vim-latexsuite || retval=1

# Return value
exit $retval

