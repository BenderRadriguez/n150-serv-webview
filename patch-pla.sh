#!/bin/bash
set -e
cd /home/umbrel/my_telegram_bot/web

python3 - <<'PY'
from pathlib import Path
r = Path('/home/umbrel/my_telegram_bot/web')

def insert_after(path, needle, add):
    p = r / path
    lines = p.read_text(encoding='utf-8').splitlines()
    out, done = [], False
    for line in lines:
        out.append(line)
        if needle in line and not done:
            out.extend(add)
            done = True
    p.write_text('\n'.join(out) + '\n', encoding='utf-8')
    return done

print('server.py:', insert_after('server.py',
    'if path == "/api/printer/preheat":',
    ['            if path == "/api/printer/preheat-pla":',
     '                return self.send_json(printer_set_temperature(200, 60))']))

print('printer.html:', insert_after('site/printer.html',
    'data-action="preheat"',
    ['      <button class="btn" data-action="preheat-pla">PLA 200/60</button>']))

print('app.js confirm:', insert_after('site/assets/app.js',
    "'preheat': 'Нагреть PETG",
    ["    'preheat-pla': 'Нагреть PLA: сопло 200°, стол 60°?',"]))

print('app.js endpoint:', insert_after('site/assets/app.js',
    "'preheat': '/api/printer/preheat'",
    ["    'preheat-pla': '/api/printer/preheat-pla',"]))

print('--- проверка (должно быть 1 1 2) ---')
for f in ['server.py', 'site/printer.html', 'site/assets/app.js']:
    print(f, '=', (r/f).read_text(encoding='utf-8').count('preheat-pla'))
PY

sudo docker compose up -d --build
