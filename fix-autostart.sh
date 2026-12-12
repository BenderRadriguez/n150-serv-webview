#!/bin/bash
set -e

sudo tee /etc/systemd/system/vpn-guide.service > /dev/null <<'EOF'
[Unit]
Description=VPN Guide web site on N150
Requires=docker.service
After=docker.service network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/home/umbrel/my_telegram_bot/web
ExecStart=/bin/sh -c 'cd /home/umbrel/my_telegram_bot/web && docker compose up -d'
ExecStop=/bin/sh -c 'cd /home/umbrel/my_telegram_bot/web && docker compose down'
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
EOF

sudo tee /etc/systemd/system/lan-gw.service > /dev/null <<'EOF'
[Unit]
Description=Restore LAN gateway forwarding rules
[Service]
Type=oneshot
ExecStart=/bin/bash /home/umbrel/my_telegram_bot/lan-gw.sh
EOF

sudo tee /etc/systemd/system/lan-gw.timer > /dev/null <<'EOF'
[Unit]
Description=Run lan-gw every minute
[Timer]
OnBootSec=1min
OnUnitActiveSec=1min
AccuracySec=10s
[Install]
WantedBy=timers.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now vpn-guide.service
sudo systemctl enable --now lan-gw.timer

echo "=== ПРОВЕРКА ==="
echo -n "vpn-guide enabled: "; systemctl is-enabled vpn-guide.service
echo -n "vpn-guide active: "; systemctl is-active vpn-guide.service
echo -n "lan-gw timer: "; systemctl is-active lan-gw.timer
systemctl list-timers | grep -i lan-gw || true
