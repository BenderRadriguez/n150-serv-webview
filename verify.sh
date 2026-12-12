#!/bin/bash
cd /home/umbrel/my_telegram_bot/web
echo "=== КОНТЕЙНЕР ==="
sudo docker ps -a --filter name=vpn_guide --format 'table {{.Names}}\t{{.Status}}'
echo "=== SYSTEMD ==="
echo -n "docker enabled: "; systemctl is-enabled docker
echo -n "docker active: "; systemctl is-active docker
echo -n "vpn-guide enabled: "; systemctl is-enabled vpn-guide.service 2>/dev/null || echo "нет юнита"
echo -n "vpn-guide active: "; systemctl is-active vpn-guide.service 2>/dev/null || echo "нет юнита"
echo "=== LAN-GW ТАЙМЕР ==="
systemctl list-timers 2>/dev/null | grep -i lan-gw || echo "таймер не найден"
echo "=== ПАТЧ PLA ==="
grep -c preheat-pla server.py site/printer.html site/assets/app.js
echo "=== СИНТАКСИС ==="
python3 -m py_compile server.py && echo "OK"
echo "=== HEALTH ==="
curl -s http://192.168.31.138:8090/api/health
