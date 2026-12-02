#!/bin/bash
# verifiera-hardning – läser av tillståndet, ändrar ingenting.
# Ligger på servern som /usr/local/bin/verifiera-hardning. Exit 0 = allt gäller.
fel=0

# 1. SELinux är enforcing
if [ "$(getenforce)" = "Enforcing" ]; then
        echo "GÄLLER SELinux är enforcing"
else
        echo "GÄLLER INTE SELinux är enforcing"; fel=1
fi

# 2. U7.2 Kvittot har rätt etikett
if ls -Z /srv/zonwebb/kvitto.txt | grep -q httpd_sys_content_t; then
        echo "GÄLLER kvitto.txt har httpd_sys_content_t"
else
        echo "GÄLLER INTE kvitto.txt har httpd_sys_content_t"; fel=1
fi

# 3. U7.3 zonvakt kör i zonvakt_t
if ps -eZ | grep -q "zonvakt_t.*zonvakt"; then
        echo "GÄLLER zonvakt kör i zonvakt_t"
else
        echo "GÄLLER INTE zonvakt kör i zonvakt_t"; fel=1
fi

exit $fel