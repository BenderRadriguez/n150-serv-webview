#!/bin/bash
set -e
cd /home/umbrel/my_telegram_bot/web

python3 - <<'PY'
from pathlib import Path
p = Path('/home/umbrel/my_telegram_bot/web/server.py')
lines = p.read_text(encoding='utf-8').splitlines()

i = next((k for k,l in enumerate(lines) if 'path == "/api/printer/preheat"' in l), None)
j = next((k for k,l in enumerate(lines) if 'path.startswith("/api/printer/")' in l), None)
if i is None or j is None or j <= i:
    raise SystemExit('Не нашёл блок маршрутов принтера')

new = [
    '            if path == "/api/printer/preheat":',
    '                return self.send_json(printer_set_temperature(220, 70))',
    '            if path == "/api/printer/preheat-pla":',
    '                return self.send_json(printer_set_temperature(200, 60))',
    '            if path == "/api/printer/cooldown":',
    '                return self.send_json(printer_set_temperature(0, 0))',
]
lines[i:j] = new
p.write_text('\n'.join(lines) + '\n', encoding='utf-8')
print('Блок маршрутов принтера восстановлен')
PY

python3 -m py_compile server.py
echo 'СИНТАКСИС OK'
sudo docker compose up -d --build
