#!/bin/bash

# Dependancies
DEPENDENCIES="gnomeconfig.sh"

# Load environment
. env.sh || exit 1

# Checking apt cache space available
echo -en "$UNKNOWN Checking apt cache..."
package-cache-clean
VARFREE=$(df /var/cache | grep / | sed 's?[a-z0-9/]* *[0-9]* *[0-9]* *\([0-9]*\) *[0-9]*% *[a-z/]*?\1?g')
if [ $VARFREE -ge 2097152 ]; then
    log "enough free space on /var/cache, proceeding with GNOME installation"
    echo -en "\r$OK Apt cache successfully checked\n"
else
    log "error: not enough free space on /var/cache, 2GB are required at least, aborting GNOME installation"
    echo -en "\r$FAIL Not enough free space in apt cache, aborting GNOME installation!\n"
    exit 1
fi

# Installing GNOME desktop
echo -en "$UNKNOWN Installing GNOME desktop (this may take a while)..."
# We use tasksel if possible, and aptitude in case of failure
# see https://wiki.debian.org/fr/DebianGnome
# TODO: check tasksel targets with `tasksel --list-tasks` for a new distro
echo "Oui" >> interactive.tmp
if tasksel install desktop gnome-desktop &> /dev/null || aptitude -q --without-recommends -o APT::Install-Recommends=no -y install ~t^desktop$ ~t^gnome-desktop$ < interactive.tmp &> /dev/null; then
    log "GNOME installation successfull"
    echo -en "\r$OK Installation complete: GNOME desktop                   \n"
else
    log "error: failed to install GNOME desktop, aborting GNOME configuration"
    echo -en "\r$FAIL Failed to install GNOME desktop, aborting GNOME configuration!\n"
    exit 1
fi
rm -f interactive.tmp

# Disabling XDMCP
echo -en "$UNKNOWN Disabling XDMCP..."
if sed -i 's?^\[xdmcp\]$?[xdmcp]\nEnable=false?' /etc/gdm3/daemon.conf; then
    log "XDMCP disabled"
    echo -en "\r$OK XDMCP disabled in GDM3 configuration\n"
else
    log "error: failed to disable XDMCP in /etc/gdm3/daemon.conf"
    echo -en "\r$FAIL Failed to disable XDMCP, the X-server is not secured!\n"
    retval=1
fi

# Removing useless packages
# Games
package-remove gnome-games aisleriot gdesklets tali gnome-chess xboard gnome-tetravex gnome-klotski gnome-nibbles hitori iagno gnome-mahjongg gnome-robots gnome-mines quadrapassel gnome-sudoku five-or-more swell-foop four-in-a-row lightsoff || retval=1
# Cheese (webcam), Empathy (instant messaging), Hamster (calendar), Polari (IRC client)
package-remove cheese || retval=1
package-remove empathy empathy-common || retval=1
package-remove hamster-applet || retval=1
package-remove polari || retval=1
# A la carte, not suited for GNOME Shell
package-remove alacarte || retval=1
# Note editor Bijiben
package-remove bijiben || retval=1
# Gnome Photos & Documents, Music
package-remove gnome-photos simple-scan gnome-documents gnome-music gnome-sound-recorder gnome-font-viewer || retval=1
# Vinagre (Remote desktop client for GNOME) & VINO (VNC client for GNOME)
package-remove vinagre vino || retval=1
# Nettool (Network diagnostic for GNOME)
package-remove gnome-nettool || retval=1
# Logs viewers
package-remove gnome-system-log gnome-logs || retval=1
# Package manager (graphical)
package-remove synaptic || retval=1
# Transmission (Bittorrent client)
package-remove transmission transmission-common transmission-gtk || retval=1

# Completing GNOME desktop installation
package-install libnotify-bin || retval=1
package-install gnome-control-center || retval=1
package-install gnome-tweak-tool || retval=1
package-install network-manager network-manager-gnome || retval=1
package-install nautilus || retval=1
package-install meld nautilus-compare || retval=1
package-install gedit || retval=1
package-install file-roller || retval=1
package-install libreoffice libreoffice-gnome libreoffice-l10n-fr libreoffice-help-fr || retval=1

# Install ATOM text editor
echo -en "$UNKNOWN Downloading Atom..."
if wget -O atom-amd64.deb https://atom.io/download/deb &> /dev/null && dpkg --install atom-amd64.deb &> /dev/null; then
    echo -en "\r$OK Installation complete: Atom     \n"
else
    echo -en "\r$WARN Failed to install: Atom       \n"
fi
rm -f atom-amd64.deb

# Copying script to /home/
echo -en "$UNKNOWN Installing user gnomeconfig scripts..."
rm -Rf /home/lost+found/ &> /dev/null
for user in `ls /home`
do
    cp gnomeconfig.sh /home/$user/gnomeconfig.sh
    chown $user:$user /home/$user/gnomeconfig.sh
    chmod 750 /home/$user/gnomeconfig.sh
    log "copied gnomeconfig.sh to /home/$user/"
done
echo -en "\r$OK User scripts for GNOME installed      \n"

# Return value
exit $retval

