#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Updating databse
start_doing "Updating database"
if updatedb > /dev/null 2>&1; then
    log "successfully updated database"
    finished_doing "$OK" "Successfully updated database"
else
    log "warning: failed to update database"
    finished_doing "$WARN" "Failed to update database!"
    retval=1
fi

# Show information about the installation process
LOGFILE_FIRST_LINE=$(grep -n "starting new installation" $logfile | tail -n 1 | cut -d ':' -f 1)
NB_CRITICAL=$(sed -n "${LOGFILE_FIRST_LINE},\$p" $logfile | grep -ic critical)
NB_ERROR=$(sed -n "${LOGFILE_FIRST_LINE},\$p" $logfile | grep -ic error)
NB_WARNING=$(sed -n "${LOGFILE_FIRST_LINE},\$p" $logfile | grep -ic warning)
START_TIMESTAMP=$(sed -n "${LOGFILE_FIRST_LINE}p" $logfile | sed 's/.*(timestamp: \(.*\))$/\1/g')
CURRENT_TIMESTAMP=$(date +"%s")
INSTALLATION_DURATION=$(( ($CURRENT_TIMESTAMP - $START_TIMESTAMP) / 60 + 1 ))
log "installation process completed (timestamp: $CURRENT_TIMESTAMP)"
if [ "$1" = "--update" ]; then
    finished_doing "$INFO" "Update completed in $INSTALLATION_DURATION minutes with $NB_ERROR error(s) and $NB_WARNING warning(s)"
    finished_doing "$INFO" "See log file ($logfile) for details"
else
    finished_doing "$INFO" "Installation completed in $INSTALLATION_DURATION minutes with $NB_ERROR error(s) and $NB_WARNING warning(s)"
    finished_doing "$INFO" "See log file ($logfile) for details"
    finished_doing "$INFO" "It is recommanded to run 'make analyze-install' to check the installation"
fi

# Send notifications if asked
if [ -x /usr/bin/notify-send ]; then
    if [ "$1" = "--update" ] && [ "$send_desktop_notifications" = "update" ] || [ "$send_desktop_notifications" = "always" ]; then
        for user in $(who | cut -d ' ' -f 1 | sort | uniq); do
            su $user -c "/usr/bin/notify-send 'System update completed.'" > /dev/null 2>&1
        done
    fi
fi

# Return value
exit $retval

