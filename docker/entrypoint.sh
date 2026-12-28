#!/bin/sh
set -eu

python manage.py migrate --noinput

if [ "${DJANGO_DEBUG:-True}" = "False" ] || [ "${DJANGO_DEBUG:-True}" = "false" ]; then
  python manage.py collectstatic --noinput
fi

exec "$@"
