#!/bin/bash -e

# Setup fusee-launcher
apk add --no-cache python3 py3-usb libusb-dev wget

mkdir -p /etc/fusee-launcher
wget https://github.com/Smeat/fusee-launcher/archive/refs/heads/master.zip
unzip -j master.zip -d /etc/fusee-launcher/
rm -f master.zip
wget -P /etc/fusee-launcher https://github.com/CTCaer/hekate/releases/download/v6.5.5/hekate_ctcaer_6.5.5_Nyx_1.9.5.zip

if compgen -G "/etc/fusee-launcher/hekate*.zip" > /dev/null; then
    unzip /etc/fusee-launcher/hekate*.zip -d /etc/fusee-launcher \
    && find /etc/fusee-launcher -name "hekate*.bin" -exec mv '{}' /etc/fusee-launcher/fusee.bin \;
elif compgen -G "/etc/fusee-launcher/fusee-primary.bin" > /dev/null; then
    find /etc/fusee-launcher -name "fusee-primary.bin" -exec mv '{}' /etc/fusee-launcher/fusee.bin \;
fi

# Create fusee-launcher service
cat > /etc/init.d/fusee-launcher <<EOF
#!/sbin/openrc-run

name="fusee-launcher"
command=/etc/fusee-launcher/modchipd.sh
command_user="root"

start_pre() {
        checkpath --directory --owner root:root --mode 0775 \
                /etc/fusee-launcher
}
EOF

chmod +x /etc/init.d/fusee-launcher

rm -f /etc/fusee-launcher/modchipd.sh

# Replace modchipd.sh
cat > /etc/fusee-launcher/modchipd.sh <<EOF
#!/usr/bin/env ash

while true; do
    /etc/fusee-launcher/fusee-launcher.py -w /etc/fusee-launcher/fusee.bin
done
EOF

chmod +x /etc/fusee-launcher/modchipd.sh
