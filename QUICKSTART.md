# Quick Start Guide

Быстрый старт для разработки Promptix Clone.

## Предварительные требования

- macOS 13.0+ (для macOS приложения)
- Xcode 14+ (для разработки macOS app)
- Node.js 18+ (для backend)
- MongoDB 6.0+ (для backend)
- Git

## Быстрый старт (5 минут)

### 1. Клонирование репозитория

```bash
git clone https://github.com/yourusername/promptix-clone.git
cd promptix-clone
```

### 2. Запуск Backend

```bash
# Установка зависимостей
make install-backend

# Или вручную
cd backend
npm install

# Запуск MongoDB (если еще не запущен)
make start-db

# Или вручную (macOS with Homebrew)
brew services start mongodb-community

# Или вручную (Linux)
sudo systemctl start mongod

# Создание .env файла
cp .env.example .env

# Редактируйте .env и добавьте ваши API ключи
nano .env
```

Минимальный `.env`:
```env
PORT=3000
MONGODB_URI=mongodb://localhost:27017/promptix
JWT_SECRET=your_secret_key_here
OPENAI_API_KEY=sk-your-key-here
FREE_TIER_DAILY_LIMIT=10
PRO_TIER_DAILY_LIMIT=1000
```

```bash
# Создание системных промптов
make seed-prompts

# Или вручную
node src/scripts/seedPrompts.js

# Запуск сервера
make start-backend

# Или вручную
npm run dev
```

Backend запустится на `http://localhost:3000`

### 3. Запуск macOS приложения

```bash
# Открыть проект в Xcode
open macos-app/Promptix.xcodeproj
```

В Xcode:
1. Выберите схему "Promptix"
2. Выберите целевое устройство "My Mac"
3. Нажмите ⌘R для сборки и запуска

При первом запуске:
1. Предоставьте Accessibility разрешения
2. Настройте API ключи в Settings

## Альтернативный запуск с Docker

```bash
# Запуск всех сервисов
make docker-up

# Просмотр логов
make docker-logs

# Остановка
make docker-down
```

## Тестирование

### Тест Backend API

```bash
# Проверка здоровья
curl http://localhost:3000/health

# Регистрация пользователя
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'

# Получение системных промптов (требуется token)
curl http://localhost:3000/api/prompts \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Тест macOS приложения

1. Запустите приложение
2. Откройте любой текстовый редактор
3. Выделите текст
4. Нажмите ⌘⇧T (или другой hotkey)
5. Текст должен быть заменен результатом от AI

## Разработка

### Backend

```bash
cd backend

# Запуск в dev режиме с автоперезагрузкой
npm run dev

# Запуск тестов
npm test

# Проверка линтинга
npm run lint
```

### macOS App

1. Откройте Xcode
2. Внесите изменения в код
3. Соберите и запустите (⌘R)
4. Для отладки используйте breakpoints

## Структура проекта

```
promptix-clone/
├── backend/              # Node.js + MongoDB backend
│   ├── src/
│   │   ├── controllers/  # API контроллеры
│   │   ├── models/       # Mongoose модели
│   │   ├── routes/       # Express routes
│   │   ├── services/     # Бизнес-логика
│   │   └── index.js      # Entry point
│   ├── package.json
│   └── .env.example
│
├── macos-app/           # Swift + SwiftUI приложение
│   ├── Promptix/
│   │   ├── Models/      # Data models
│   │   ├── Views/       # SwiftUI views
│   │   ├── Services/    # API & Text services
│   │   └── Utils/       # Utilities
│   └── Promptix.xcodeproj
│
├── docs/                # Документация
│   ├── API.md
│   ├── ARCHITECTURE.md
│   └── DEPLOYMENT.md
│
├── README.md
├── QUICKSTART.md (этот файл)
└── Makefile
```

## Полезные команды

```bash
# Backend
make start-backend      # Запустить backend
make stop-backend       # Остановить backend
make seed-prompts       # Создать системные промпты
make test-backend       # Запустить тесты

# Database
make start-db           # Запустить MongoDB
make stop-db            # Остановить MongoDB

# Docker
make docker-up          # Запустить с Docker
make docker-down        # Остановить Docker
make docker-logs        # Посмотреть логи

# Общее
make clean              # Очистить build файлы
make help               # Показать help
```

## Типичные проблемы

### Backend не запускается

**Проблема:** `Error: Cannot find module`
**Решение:**
```bash
cd backend
rm -rf node_modules
npm install
```

**Проблема:** `MongoDB connection error`
**Решение:**
```bash
# Проверьте, что MongoDB запущен
brew services list | grep mongodb
# Или
sudo systemctl status mongod

# Запустите MongoDB
make start-db
```

### macOS App не собирается

**Проблема:** Build errors в Xcode
**Решение:**
1. Product → Clean Build Folder (⌘⇧K)
2. Проверьте Bundle Identifier в настройках проекта
3. Проверьте signing & capabilities

**Проблема:** Приложение не работает с текстом
**Решение:**
1. System Settings → Privacy & Security → Accessibility
2. Добавьте Promptix в список
3. Перезапустите приложение

### API ключи

**Проблема:** `AI service temporarily unavailable`
**Решение:**
1. Проверьте `.env` файл в backend
2. Убедитесь, что API ключи правильные
3. Или используйте собственные API ключи в macOS app

## Следующие шаги

1. Прочитайте [README.md](README.md) для полной документации
2. Изучите [API.md](docs/API.md) для API документации
3. Посмотрите [ARCHITECTURE.md](docs/ARCHITECTURE.md) для понимания архитектуры
4. Прочитайте [CONTRIBUTING.md](CONTRIBUTING.md) для участия в разработке

## Получение помощи

- GitHub Issues: [создать issue](https://github.com/yourusername/promptix-clone/issues)
- Документация: [docs/](docs/)
- Оригинальный проект: https://promptix.app/

## Лицензия

MIT License - см. [LICENSE](LICENSE)
