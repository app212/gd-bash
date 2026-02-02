# Bash backup script with cron and systemd service

1. Copy `backup.sh` to `/usr/local/bin/backup.sh` and make it executable `chmod +x`
2. Copy `backup.conf` to `/etc/backup.conf`
3. Copy `backup.service` to `/etc/systemd/system/backup.service` and enable it `systemctl enable backup.service`
4. Copy `backup_cron` to `/etc/cron.d/backup_cron`
5. `chown root:root /etc/cron.d/backup_cron`
6. `chmod 644 /etc/cron.d/backup_cron`
