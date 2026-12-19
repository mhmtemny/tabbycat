#!/bin/bash
set -e

# Yerel Redis'i sadece RAM'de calisacak sekilde arka planda baslat
redis-server --daemonize yes --save "" --appendonly no --bind 127.0.0.1 --port 6379
until redis-cli ping >/dev/null 2>&1; do
  sleep 0.2
done

export USE_LOCAL_REDIS=1
export PYTHONPATH=/tcd/tabbycat
cd /tcd/tabbycat

# Arka plan iscisini baslat (juri atama, salon atama, e-posta kuyrugu)
(while true; do
  python manage.py runworker adjallocation venues notifications
  sleep 2
done) &

# Hem HTTP hem WebSocket icin Daphne (ASGI) sunucusunu baslat
exec python -m daphne -b 0.0.0.0 -p "${PORT:-8000}" --proxy-headers asgi:application
