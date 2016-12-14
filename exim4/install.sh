#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Ask for root email address and SMTP configuration
required-var MAIL_ROOT "root email address"
required-var SMTP_SERVER "SMTP server (ex.: smtp.gmail.com:587)"
required-var SMTP_LOGIN "SMTP login"
required-var SMTP_PASSWD "SMTP password" --passwd
# We use exim4 to send mails over SMTP, it should be installed by default
# http://elliptips.info/guide-debian-7-envoi-de-mails-ligne-de-commande/
package-install exim4
if [ $? -eq 0 ]; then
    sed -i -e 's/^dc_smarthost=\(.*\)$/dc_smarthost='"'$SMTP_SERVER'"'/g' /etc/exim4/update-exim4.conf.conf
    sed -i -e 's/^dc_eximconfig_configtype=\(.*\)$/dc_eximconfig_configtype='"'"'satellite'"'"'/g' /etc/exim4/update-exim4.conf.conf
    if [ $(cat /etc/exim4/passwd.client | grep -c -v '#') -eq 0 ]; then
        echo -e "*:${SMTP_LOGIN}:${SMTP_PASSWD}" >> /etc/exim4/passwd.client
    fi
    if update-exim4.conf &> /dev/null; then
        log "successfully reloaded exim4 configuration"
        echo -en "$OK Package configuration completed: exim4\n"
        echo -e "This email was sent on $(date) and confirms that exim4 has been successfully installed and configured on $HOSTNAME." | mail -s "Testing mail sending over SMTP" $MAIL_ROOT
    else
        log "error: failed to load new exim4 configuration"
        echo -en "$FAIL Failed to load new exim4 configuration!\n"
        retval=1
    fi
else
    retval=1
fi

# Return value
exit $retval

