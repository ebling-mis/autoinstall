#!/bin/bash

# Dependancies
DEPENDENCIES="gnomeconfig.sh"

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
    log "error: not enough free space on /var/cache, 2GB are required at least, aborting GNOME installation"
    echo -en "\r$FAIL Not enough free space in aptitude cache, aborting GNOME installation!\n"
    exit 1
fi

# Installing GNOME desktop
echo -en "$UNKNOWN Installing GNOME desktop (this may take a while)..."
# We use tasksel if possible, and aptitude in case of failure
# see https://wiki.debian.org/fr/DebianGnome
# TODO: check tasksel targets with tasksel --list-tasks for a new distro
echo "Oui" >> interactive.tmp
tasksel install desktop gnome-desktop &> /dev/null || aptitude -q --without-recommends -o APT::Install-Recommends=no -y install ~t^desktop$ ~t^gnome-desktop$ < interactive.tmp &> /dev/null
if [ $? -eq 0 ]; then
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
sed -i 's?^\[xdmcp\]$?[xdmcp]\nEnable=false?' /etc/gdm3/daemon.conf
if [ $? -eq 0 ]; then
    log "XDMCP disabled"
    echo -en "\r$OK XDMCP disabled in GDM3 configuration\n"
else
    log "error: failed to disable XDMCP in /etc/gdm3/daemon.conf"
    echo -en "\r$FAIL Failed to disable XDMCP, the X-server is not secured!\n"
    retval=1
fi

# Removing useless packages (default games)
package-remove aisleriot
[ $? -eq 0 ] || retval=1
package-remove gdesklets
[ $? -eq 0 ] || retval=1
package-remove rygel
[ $? -eq 0 ] || retval=1

# Completing GNOME desktop installation
package-install gnome-tweak-tool
[ $? -eq 0 ] || retval=1
package-install network-manager network-manager-gnome
[ $? -eq 0 ] || retval=1
package-install gedit
[ $? -eq 0 ] || retval=1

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

