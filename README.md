# Promptix Clone - AI Assistant for macOS

Клон проекта Promptix - macOS приложение, которое позволяет использовать AI в любом приложении через горячие клавиши.

## Возможности

- 🚀 Быстрое выполнение AI промптов через горячие клавиши
- 📝 Работа с выделенным текстом в любом приложении
- 🔄 Автоматическая замена текста результатом от AI
- 🎯 Поддержка нескольких AI провайдеров (OpenAI, Grok, DeepSeek)
- 💾 Управление пользовательскими промптами
- 📊 Статистика использования
- 🔐 Система авторизации и тарифов
- 🔑 Поддержка собственных API ключей
- 📦 Import/Export промптов

## Архитектура проекта

```
Promptix_clone/
├── backend/              # Node.js + MongoDB backend
│   ├── src/
│   │   ├── controllers/  # Контроллеры API
│   │   ├── models/       # Mongoose модели
│   │   ├── routes/       # Маршруты API
│   │   ├── services/     # Бизнес-логика
│   │   ├── middleware/   # Middleware (auth, etc.)
│   │   └── config/       # Конфигурация
│   └── package.json
│
├── macos-app/           # Swift + SwiftUI приложение
│   ├── Promptix/
│   │   ├── Models/      # Модели данных
│   │   ├── Views/       # SwiftUI интерфейс
│   │   ├── Services/    # Сервисы (API, Text)
│   │   └── Utils/       # Утилиты (Hotkey)
│   └── Promptix.xcodeproj
│
└── docs/                # Документация
```

## Технологический стек

### Backend
- **Node.js** - Runtime
- **Express** - Web framework
- **MongoDB** - База данных
- **Mongoose** - ODM
- **JWT** - Авторизация
- **Axios** - HTTP клиент
- **bcryptjs** - Хеширование паролей

### macOS App
- **Swift 5+** - Язык программирования
- **SwiftUI** - UI фреймворк
- **AppKit** - Системные интеграции
- **Carbon** - Работа с клавиатурой

## Установка и запуск

### Backend

1. Установите MongoDB:
```bash
brew install mongodb-community
brew services start mongodb-community
```

2. Перейдите в директорию backend:
```bash
cd backend
```

3. Установите зависимости:
```bash
npm install
```

4. Создайте файл `.env`:
```bash
cp .env.example .env
```

5. Настройте `.env` файл:
```env
PORT=3000
NODE_ENV=development
MONGODB_URI=mongodb://localhost:27017/promptix
JWT_SECRET=your_secret_key_here
JWT_EXPIRES_IN=7d

# API ключи для AI провайдеров
OPENAI_API_KEY=your_openai_key
GROK_API_KEY=your_grok_key
DEEPSEEK_API_KEY=your_deepseek_key

# Лимиты
FREE_TIER_DAILY_LIMIT=10
PRO_TIER_DAILY_LIMIT=1000
```

6. Запустите сервер:
```bash
npm run dev
```

Backend будет доступен на `http://localhost:3000`

### macOS приложение

1. Откройте проект в Xcode:
```bash
open macos-app/Promptix.xcodeproj
```

2. Настройте Bundle Identifier в настройках проекта

3. Соберите и запустите приложение (⌘R)

4. Предоставьте необходимые разрешения:
   - Accessibility (для чтения/замены текста)
   - Apple Events (для взаимодействия с системой)

## Использование

### Базовый workflow

1. **Выделите текст** в любом приложении
2. **Нажмите горячую клавишу** промпта (например, ⌘⇧T для перевода)
3. **Получите результат** - выделенный текст автоматически заменится на результат от AI

### Конфигурация

#### Режимы работы

**1. Без регистрации + собственный API ключ**
- Не требует регистрации
- Используется ваш API ключ OpenAI/Grok/DeepSeek
- Запросы идут напрямую в AI сервис
- Без ограничений по количеству запросов

**2. С регистрацией + Backend API**
- Требует регистрации
- Используются API ключи backend
- Есть лимиты: 10 запросов/день (Free), 1000 запросов/день (Pro)
- Синхронизация промптов между устройствами

**3. С регистрацией + собственный API ключ**
- Требует регистрации
- Используется ваш API ключ
- Синхронизация промптов
- Без ограничений по количеству запросов

### Управление промптами

#### Создание промпта

1. Откройте приложение
2. Перейдите в раздел "Prompts"
3. Нажмите кнопку "+"
4. Заполните форму:
   - **Name**: Название промпта
   - **Description**: Описание (опционально)
   - **Template**: Шаблон промпта (используйте `{selected_text}` для вставки выделенного текста)
   - **Category**: Категория промпта
   - **Hotkey**: Горячая клавиша (опционально)

Пример шаблона:
```
Translate the following text to English:

{selected_text}
```

#### Импорт/Экспорт промптов

**Экспорт:**
1. Откройте "Prompts"
2. Нажмите кнопку "Export"
3. Скопируйте JSON

**Импорт:**
1. Откройте "Prompts"
2. Нажмите кнопку "Import"
3. Вставьте JSON с промптами

### Предустановленные промпты

При первом запуске доступны следующие промпты:

1. **Translate to English** (⌘⇧T)
   - Перевод на английский язык

2. **Fix Grammar** (⌘⇧G)
   - Исправление грамматических ошибок

3. **Improve Writing** (⌘⇧I)
   - Улучшение текста

4. **Summarize** (⌘⇧S)
   - Создание краткого резюме

## API Endpoints

### Authentication

- `POST /api/auth/register` - Регистрация
- `POST /api/auth/login` - Вход
- `GET /api/auth/profile` - Получить профиль (требует auth)
- `PUT /api/auth/api-keys` - Обновить API ключи (требует auth)
- `PUT /api/auth/preferences` - Обновить настройки (требует auth)

### Prompts

- `GET /api/prompts` - Получить все промпты (требует auth)
- `GET /api/prompts/:id` - Получить промпт (требует auth)
- `POST /api/prompts` - Создать промпт (требует auth)
- `PUT /api/prompts/:id` - Обновить промпт (требует auth)
- `DELETE /api/prompts/:id` - Удалить промпт (требует auth)
- `POST /api/prompts/import` - Импортировать промпты (требует auth)
- `GET /api/prompts/export/all` - Экспортировать промпты (требует auth)

### Execute

- `POST /api/execute` - Выполнить промпт (опциональный auth)
- `GET /api/execute/usage` - Статистика использования (требует auth)

## Разработка

### Backend

```bash
cd backend
npm run dev  # Запуск с автоперезагрузкой
npm test     # Запуск тестов
```

### macOS App

1. Откройте Xcode
2. Внесите изменения
3. Соберите (⌘B) и запустите (⌘R)

### Отладка

- Backend логи выводятся в консоль
- macOS app логи доступны в Console.app (фильтр: Promptix)

## Deployment

### Backend

1. Настройте production сервер (DigitalOcean, AWS, etc.)
2. Установите Node.js и MongoDB
3. Клонируйте репозиторий
4. Установите зависимости: `npm install --production`
5. Настройте `.env` для production
6. Используйте PM2 для управления процессом:
```bash
npm install -g pm2
pm2 start src/index.js --name promptix-backend
```

### macOS App

#### Создание DMG образа

1. Заархивируйте приложение
2. Используйте `create-dmg`:
```bash
npm install -g create-dmg
create-dmg Promptix.app
```

#### Подписание приложения

```bash
# Подписание приложения
codesign --force --deep --sign "Developer ID Application: Your Name" Promptix.app

# Notarization (для распространения вне App Store)
xcrun altool --notarize-app \
  --primary-bundle-id "com.promptix.app" \
  --username "your@email.com" \
  --password "@keychain:AC_PASSWORD" \
  --file Promptix.dmg
```

## Sparkle (Auto-updates)

Для автоматических обновлений используется [Sparkle](https://sparkle-project.org/).

1. Добавьте Sparkle в проект через Swift Package Manager
2. Настройте appcast.xml с информацией об обновлениях
3. Разместите обновления на сервере

## Безопасность

- API ключи хранятся локально в macOS Keychain
- Backend использует JWT для авторизации
- Пароли хешируются с помощью bcrypt
- История запросов не сохраняется
- Приложение не отслеживает ввод пользователя

## Лицензия

MIT License

## Автор

Клон оригинального проекта Promptix для образовательных целей.

## Ссылки

- Оригинальный проект: https://promptix.app/
- Оригинальный пост: https://vc.ru/services/1564809-promptix-ispolzuite-ii-v-lyubom-prilozhenii-macos

## Поддержка

Для вопросов и предложений создавайте Issues в GitHub.
