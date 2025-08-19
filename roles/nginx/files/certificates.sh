#!/bin/bash
date | tee -a /var/log/certificates.log
/usr/local/bin/certbot renew --post-hook "nginx -s reload" | grep '  /etc' | tee -a /var/log/certificates.log