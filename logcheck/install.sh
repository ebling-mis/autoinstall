#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Asking for the root email address
required-var MAIL_ROOT "root email address"
# Installing logcheck
package-install logcheck
if [ $? -eq 0 ]; then
    # Specify where to send emails
    sed -i -e 's?^SENDMAILTO=.*?SENDMAILTO="'"$MAIL_ROOT"'"?' /etc/logcheck/logcheck.conf
    # Which logs are analyzed
    if [ $(grep -ic messages /etc/logcheck/logcheck.logfiles) -eq 0 ]; then
        echo -e "/var/log/messages" >> /etc/logcheck/logcheck.logfiles
    fi
    if [ $(grep -ic kern.log /etc/logcheck/logcheck.logfiles) -eq 0 ]; then
        echo -e "/var/log/kern.log" >> /etc/logcheck/logcheck.logfiles
    fi
    # Frequency
    #sed -i 's?[0-9]\{1,2\} \* \* \* \*?17 4 * * *?g' /etc/cron.d/logcheck
    # Specific rules (exclusions)
    ## TODO: add a file /etc/logcheck/ignore.d.server/local
    ## containing regexp to exclude from mails
    log "successfully configured logcheck"
    echo -en "$OK Package configuration completed: logcheck\n"
else
    return 1
fi

# Return value
exit $retval

