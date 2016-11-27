#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Updating databse
echo -en "$UNKNOWN Updating database..."
if updatedb &> /dev/null; then
    log "successfully updated database"
    echo -en "\r$OK Successfully updated database\n"
else
    log "warning: failed to update database"
    echo -en "\r$WARN Failed to update database!\n"
    retval=1
fi

# Reset variables that have been modified by the scripts
sed -i -e 's/^.*#old:\(.*\)/\1/g' $ROOT/vars.sh

# Show information about the installation process
LOGFILE_FIRST_LINE=$(grep -n "starting new installation" $AUTOINSTALL_LOG_FILE | tail -n 1 | cut -d ':' -f 1)
NB_CRITICAL=$(sed -n "${LOGFILE_FIRST_LINE},\$p" $AUTOINSTALL_LOG_FILE | grep -ic critical)
NB_ERROR=$(sed -n "${LOGFILE_FIRST_LINE},\$p" $AUTOINSTALL_LOG_FILE | grep -ic error)
NB_WARNING=$(sed -n "${LOGFILE_FIRST_LINE},\$p" $AUTOINSTALL_LOG_FILE | grep -ic warning)
START_TIMESTAMP=$(sed -n "${LOGFILE_FIRST_LINE}p" $AUTOINSTALL_LOG_FILE | sed 's/.*(timestamp: \(.*\))$/\1/g')
CURRENT_TIMESTAMP=$(date +"%s")
INSTALLATION_DURATION=$(( ($CURRENT_TIMESTAMP - $START_TIMESTAMP) / 60 + 1 ))
log "installation process completed (timestamp: $CURRENT_TIMESTAMP)"
if [ "$1" = "--update" ]; then
    echo -en "$INFO Update completed in $INSTALLATION_DURATION minutes with $NB_ERROR error(s) and $NB_WARNING warning(s)\n"
    echo -en "$INFO See log file ($AUTOINSTALL_LOG_FILE) for details\n"
else
    echo -en "$INFO Installation completed in $INSTALLATION_DURATION minutes with $NB_ERROR error(s) and $NB_WARNING warning(s)\n"
    echo -en "$INFO See log file ($AUTOINSTALL_LOG_FILE) for details\n"
    echo -en "$INFO It is recommanded to run 'make analyze-install' to check the installation\n"
fi

# Send notifications if asked
if [ -x /usr/bin/notify-send ] && [ $SEND_DESKTOP_NOTIFICATIONS -ne 0 ]; then
    for user in $(who | cut -d ' ' -f 1 | sort | uniq); do
        if [ "$1" = "--update" ]; then
            su $user -c "/usr/bin/notify-send 'System update completed.'" &> /dev/null
        else
            su $user -c "/usr/bin/notify-send 'System installation and configuration completed.'" &> /dev/null
        fi
    done
fi

# Return value
exit $retval

