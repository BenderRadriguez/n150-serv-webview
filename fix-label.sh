#!/bin/bash
set -e
cd /home/umbrel/my_telegram_bot/web
python3 - <<'PY'
from pathlib import Path
p = Path('site/printer.html')
t = p.read_text(encoding='utf-8')
old = '<button class="btn" data-action="preheat-pla">PLA 200/60</button>'
new = '<button class="btn" data-action="preheat-pla">🔥 Preheat PLA · 200/60</button>'
p.write_text(t.replace(old, new, 1), encoding='utf-8')
print('ПОДПИСЬ:', 'OK' if new in p.read_text(encoding='utf-8') else 'НЕ НАЙДЕНА')
PY
