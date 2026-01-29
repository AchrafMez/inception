#!/bin/sh
set -e

FTP_USER=$(sed -n '1p' /run/secrets/ftp_credentials)
FTP_PASS=$(sed -n '2p' /run/secrets/ftp_credentials)

adduser -D -h /var/www/html "$FTP_USER"
echo "$FTP_USER:$FTP_PASS" | chpasswd

cat > /etc/vsftpd/vsftpd.conf << EOF
listen=YES
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
dirmessage_enable=YES
xferlog_enable=YES
connect_from_port_20=YES
chroot_local_user=YES
allow_writeable_chroot=YES
seccomp_sandbox=NO
pasv_enable=YES
pasv_min_port=21100
pasv_max_port=21110
pasv_address=127.0.0.1
EOF

echo "Starting vsftpd..."
exec /usr/sbin/vsftpd /etc/vsftpd/vsftpd.conf
