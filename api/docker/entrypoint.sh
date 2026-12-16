#!/bin/sh
set -e

cd /var/www/html

if [ ! -f .env ]; then
  cp .env.example .env
fi

# Keep .env aligned with Compose environment (host networking uses 127.0.0.1).
for key in APP_KEY APP_URL APP_TIMEZONE DB_HOST DB_PORT DB_DATABASE DB_USERNAME DB_PASSWORD; do
  eval val=\$$key
  if [ -n "$val" ]; then
    if grep -q "^${key}=" .env; then
      sed -i "s|^${key}=.*|${key}=${val}|" .env
    else
      echo "${key}=${val}" >> .env
    fi
  fi
done

php artisan key:generate --force --no-interaction 2>/dev/null || true
php artisan config:clear --no-interaction 2>/dev/null || true

echo "Waiting for Postgres..."
until php -r "
  try {
    new PDO(
      sprintf('pgsql:host=%s;port=%s;dbname=%s', getenv('DB_HOST') ?: '127.0.0.1', getenv('DB_PORT') ?: '5432', getenv('DB_DATABASE') ?: 'hr_app'),
      getenv('DB_USERNAME') ?: 'hrapp',
      getenv('DB_PASSWORD') ?: 'password'
    );
    exit(0);
  } catch (Throwable \$e) {
    exit(1);
  }
"; do
  sleep 2
done

php artisan migrate --force --no-interaction
php artisan db:seed --force --no-interaction

exec php artisan serve --host=0.0.0.0 --port=8000