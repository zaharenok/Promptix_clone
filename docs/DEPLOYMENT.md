# Deployment Guide

Руководство по развертыванию Promptix Clone в production.

## Backend Deployment

### Подготовка сервера

1. **Создайте сервер** (DigitalOcean, AWS, etc.)
   - Минимальные требования: 1GB RAM, 1 CPU
   - Рекомендуется: 2GB RAM, 2 CPU
   - OS: Ubuntu 20.04 LTS или новее

2. **Установите Node.js**
```bash
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs
```

3. **Установите MongoDB**
```bash
wget -qO - https://www.mongodb.org/static/pgp/server-6.0.asc | sudo apt-key add -
echo "deb [ arch=amd64,arm64 ] https://repo.mongodb.org/apt/ubuntu focal/mongodb-org/6.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-6.0.list
sudo apt-get update
sudo apt-get install -y mongodb-org
sudo systemctl start mongod
sudo systemctl enable mongod
```

4. **Установите PM2**
```bash
sudo npm install -g pm2
```

### Развертывание приложения

1. **Клонируйте репозиторий**
```bash
git clone https://github.com/yourusername/promptix-clone.git
cd promptix-clone/backend
```

2. **Установите зависимости**
```bash
npm install --production
```

3. **Создайте .env файл**
```bash
nano .env
```

Содержимое:
```env
PORT=3000
NODE_ENV=production
MONGODB_URI=mongodb://localhost:27017/promptix
JWT_SECRET=your_very_strong_secret_key_here
JWT_EXPIRES_IN=7d

# AI Provider API Keys
OPENAI_API_KEY=sk-...
GROK_API_KEY=xai-...
DEEPSEEK_API_KEY=sk-...

# Rate Limits
FREE_TIER_DAILY_LIMIT=10
PRO_TIER_DAILY_LIMIT=1000

# CORS
ALLOWED_ORIGINS=https://yourdomain.com,https://app.yourdomain.com
```

4. **Создайте системные промпты**
```bash
node src/scripts/seedPrompts.js
```

5. **Запустите приложение через PM2**
```bash
pm2 start src/index.js --name promptix-backend -i max
pm2 save
pm2 startup
```

6. **Настройте Nginx** (опционально, для reverse proxy)
```bash
sudo apt-get install nginx

sudo nano /etc/nginx/sites-available/promptix
```

Содержимое:
```nginx
server {
    listen 80;
    server_name api.yourdomain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/promptix /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

7. **Установите SSL сертификат** (Let's Encrypt)
```bash
sudo apt-get install certbot python3-certbot-nginx
sudo certbot --nginx -d api.yourdomain.com
```

### Мониторинг

```bash
# Просмотр логов
pm2 logs promptix-backend

# Статус приложения
pm2 status

# Метрики
pm2 monit
```

## macOS App Deployment

### Сборка для распространения

1. **Подготовка**
   - Получите Apple Developer аккаунт
   - Создайте Developer ID сертификат
   - Настройте App ID

2. **Сборка в Xcode**
   - Выберите схему "Release"
   - Product → Archive
   - Экспортируйте .app

3. **Подписание приложения**
```bash
codesign --deep --force --verify --verbose \
  --sign "Developer ID Application: Your Name (TEAM_ID)" \
  --options runtime \
  Promptix.app
```

4. **Создание DMG**

Установите create-dmg:
```bash
npm install -g create-dmg
```

Создайте DMG:
```bash
create-dmg Promptix.app \
  --dmg-title="Promptix" \
  --app-drop-link 300 200 \
  --icon "Promptix.app" 100 200 \
  --window-size 500 400
```

5. **Notarization** (для macOS 10.15+)

```bash
# Создайте app-specific password в Apple ID
# Сохраните в Keychain
xcrun notarytool store-credentials "AC_PASSWORD" \
  --apple-id "your@email.com" \
  --team-id "TEAM_ID" \
  --password "app-specific-password"

# Отправьте на notarization
xcrun notarytool submit Promptix.dmg \
  --keychain-profile "AC_PASSWORD" \
  --wait

# Прикрепите ticket
xcrun stapler staple Promptix.dmg
```

6. **Проверка**
```bash
spctl -a -t open --context context:primary-signature -v Promptix.app
```

### Распространение

#### Вариант 1: Через сайт

1. Загрузите DMG на сервер
2. Создайте appcast.xml для Sparkle:

```xml
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Promptix</title>
    <item>
      <title>Version 1.0.0</title>
      <sparkle:releaseNotesLink>
        https://yourdomain.com/releasenotes/1.0.0.html
      </sparkle:releaseNotesLink>
      <pubDate>Mon, 01 Jan 2025 10:00:00 +0000</pubDate>
      <enclosure
        url="https://yourdomain.com/downloads/Promptix-1.0.0.dmg"
        sparkle:version="1.0.0"
        sparkle:shortVersionString="1.0.0"
        length="10485760"
        type="application/octet-stream"
        sparkle:edSignature="SIGNATURE_HERE"
      />
    </item>
  </channel>
</rss>
```

3. Настройте Sparkle в приложении

#### Вариант 2: App Store

1. Подготовьте приложение для App Store
2. Создайте App Store Connect listing
3. Загрузите через Xcode
4. Отправьте на ревью

## Continuous Deployment

### Backend CI/CD с GitHub Actions

Создайте `.github/workflows/deploy-backend.yml`:

```yaml
name: Deploy Backend

on:
  push:
    branches: [ main ]
    paths:
      - 'backend/**'

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Deploy to server
        uses: appleboy/ssh-action@master
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          script: |
            cd /path/to/promptix-clone/backend
            git pull origin main
            npm install --production
            pm2 restart promptix-backend
```

### macOS App CI/CD

Создайте `.github/workflows/build-macos.yml`:

```yaml
name: Build macOS App

on:
  push:
    branches: [ main ]
    paths:
      - 'macos-app/**'

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v2

      - name: Build
        run: |
          cd macos-app
          xcodebuild -project Promptix.xcodeproj \
            -scheme Promptix \
            -configuration Release \
            archive -archivePath Promptix.xcarchive

      - name: Export
        run: |
          xcodebuild -exportArchive \
            -archivePath Promptix.xcarchive \
            -exportPath ./build \
            -exportOptionsPlist ExportOptions.plist

      - name: Upload artifact
        uses: actions/upload-artifact@v2
        with:
          name: Promptix
          path: build/Promptix.app
```

## Мониторинг и логирование

### Backend

1. **PM2 Monitoring**
```bash
pm2 install pm2-logrotate
pm2 set pm2-logrotate:max_size 10M
pm2 set pm2-logrotate:retain 7
```

2. **Sentry** (для отслеживания ошибок)
```bash
npm install @sentry/node
```

Добавьте в `src/index.js`:
```javascript
const Sentry = require("@sentry/node");

Sentry.init({
  dsn: process.env.SENTRY_DSN,
  environment: process.env.NODE_ENV,
});
```

### macOS App

Интегрируйте Crashlytics или Sentry для отслеживания крашей.

## Backup

### MongoDB Backup

Создайте cron job:
```bash
crontab -e
```

Добавьте:
```
0 2 * * * mongodump --out /backup/mongodb/$(date +\%Y\%m\%d) --gzip
0 3 * * 0 find /backup/mongodb -type d -mtime +30 -exec rm -rf {} \;
```

## Security Checklist

- [ ] Используйте сильные JWT секреты
- [ ] Включите HTTPS
- [ ] Настройте файрвол (UFW)
- [ ] Отключите root SSH login
- [ ] Используйте SSH ключи
- [ ] Регулярно обновляйте зависимости
- [ ] Настройте rate limiting
- [ ] Мониторинг безопасности (Fail2Ban)
- [ ] Регулярные бэкапы
- [ ] Логирование всех действий

## Troubleshooting

### Backend не запускается
```bash
# Проверьте логи
pm2 logs promptix-backend

# Проверьте статус MongoDB
sudo systemctl status mongod

# Проверьте порты
sudo netstat -tulpn | grep LISTEN
```

### macOS App не открывается
- Проверьте сертификат подписи
- Проверьте notarization статус
- Проверьте accessibility permissions
- Проверьте логи: Console.app → filter: Promptix

## Support

Для помощи создавайте Issues на GitHub.
