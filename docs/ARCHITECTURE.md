# Promptix Clone Architecture

Документация архитектуры проекта Promptix Clone.

## Общая архитектура

```
┌─────────────────────────────────────────────────────────┐
│                    macOS Application                     │
│  ┌───────────────────────────────────────────────────┐  │
│  │              SwiftUI Interface                     │  │
│  │  ┌─────────┐  ┌──────────┐  ┌─────────────────┐  │  │
│  │  │ Prompts │  │ Settings │  │ Usage Stats     │  │  │
│  │  │ View    │  │ View     │  │ View            │  │  │
│  │  └─────────┘  └──────────┘  └─────────────────┘  │  │
│  └───────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────┐  │
│  │                 Services Layer                     │  │
│  │  ┌──────────┐  ┌────────────┐  ┌──────────────┐  │  │
│  │  │   API    │  │    Text    │  │   Hotkey     │  │  │
│  │  │ Service  │  │  Service   │  │   Monitor    │  │  │
│  │  └──────────┘  └────────────┘  └──────────────┘  │  │
│  └───────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────┐  │
│  │                  AppState                          │  │
│  │     (ObservableObject, Single Source of Truth)    │  │
│  └───────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
                            │
                            │ HTTP/REST
                            ▼
┌─────────────────────────────────────────────────────────┐
│                    Backend API                          │
│  ┌───────────────────────────────────────────────────┐  │
│  │                  Express Routes                    │  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────────┐    │  │
│  │  │   Auth   │  │ Prompts  │  │   Execute    │    │  │
│  │  │  Routes  │  │  Routes  │  │   Routes     │    │  │
│  │  └──────────┘  └──────────┘  └──────────────┘    │  │
│  └───────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────┐  │
│  │                  Controllers                       │  │
│  │  (Business Logic & Request Handling)              │  │
│  └───────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────┐  │
│  │                    Services                        │  │
│  │  ┌─────────────┐  ┌──────────────────────────┐   │  │
│  │  │ AI Service  │  │   Usage Service          │   │  │
│  │  │ (OpenAI,    │  │   (Tracking & Limits)    │   │  │
│  │  │  Grok,      │  │                          │   │  │
│  │  │  DeepSeek)  │  │                          │   │  │
│  │  └─────────────┘  └──────────────────────────┘   │  │
│  └───────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────┐  │
│  │              Mongoose Models                       │  │
│  │  ┌──────┐  ┌────────┐  ┌────────────────────┐    │  │
│  │  │ User │  │ Prompt │  │       Usage        │    │  │
│  │  └──────┘  └────────┘  └────────────────────┘    │  │
│  └───────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
                            │
                            ▼
                    ┌───────────────┐
                    │    MongoDB    │
                    └───────────────┘
```

## macOS Application

### Архитектура MVVM

Приложение использует архитектуру Model-View-ViewModel с SwiftUI.

#### Models
- **Prompt**: Модель промпта
- **User**: Модель пользователя
- **AppState**: Глобальное состояние приложения (ViewModel)
- **Settings**: Настройки приложения

#### Views
- **ContentView**: Главный контейнер с TabView
- **PromptsView**: Управление промптами
- **SettingsView**: Настройки
- **UsageView**: Статистика использования
- **MenuBarView**: Menu bar extra

#### Services
- **APIService**: HTTP клиент для backend API
- **TextService**: Работа с выделенным текстом
  - Получение выделенного текста
  - Замена текста
  - Выполнение промптов

#### Utils
- **HotkeyMonitor**: Мониторинг горячих клавиш
  - Регистрация хоткеев
  - Обработка событий клавиатуры
  - Event Tap для глобальных хоткеев

### Поток данных

```
User Action → View → AppState → Service → API/System
                ↑                           │
                └───────── Update ──────────┘
```

### Работа с выделенным текстом

```
1. User selects text in any app
2. User presses hotkey (e.g., ⌘⇧T)
3. HotkeyMonitor catches event
4. TextService.getSelectedText()
   - Saves clipboard
   - Simulates ⌘C
   - Gets text from clipboard
   - Restores clipboard
5. Execute prompt with AI
6. TextService.replaceSelectedText(result)
   - Saves clipboard
   - Puts result in clipboard
   - Simulates ⌘V
   - Restores clipboard
```

## Backend API

### Архитектура MVC

Backend использует модель MVC (Model-View-Controller).

#### Routes
Определяют эндпоинты API и связывают их с контроллерами.

#### Controllers
- **AuthController**: Аутентификация и управление пользователями
- **PromptController**: CRUD операции для промптов
- **ExecuteController**: Выполнение промптов с AI

#### Services
- **AIService**: Интеграция с AI провайдерами
  - Поддержка OpenAI, Grok, DeepSeek
  - Автоматический выбор провайдера
  - Обработка ошибок

- **UsageService**: Отслеживание использования
  - Проверка лимитов
  - Запись статистики
  - Агрегация данных

#### Models
- **User**: Пользователь с auth и настройками
- **Prompt**: Промпты (пользовательские и системные)
- **Usage**: Статистика использования

#### Middleware
- **authMiddleware**: JWT аутентификация
- **optionalAuth**: Опциональная аутентификация

### Поток запроса

```
HTTP Request → Route → Middleware → Controller → Service → Model → Database
                                                              ↓
HTTP Response ←────────────────────────────────────────────┘
```

### Выполнение промпта

```
1. Client sends POST /api/execute
   - promptId
   - selectedText
   - provider (optional)
   - useOwnApiKey (optional)

2. Execute Controller:
   a. Validates request
   b. Gets prompt from DB
   c. Checks authentication (if backend API)
   d. Checks daily limits (if backend API)
   e. Selects AI provider
   f. Gets API key (user's or backend's)

3. AI Service:
   a. Builds full prompt (template + selected text)
   b. Calls AI provider API
   c. Gets response
   d. Returns result

4. Usage Service (if authenticated):
   a. Records usage
   b. Updates statistics

5. Returns result to client
```

## Режимы работы

### 1. Offline Mode (без backend)
```
macOS App → AI Provider (with user's API key) → macOS App
```
- Не требует регистрации
- Промпты хранятся локально
- Прямые запросы к AI провайдеру

### 2. Backend Mode (с backend API)
```
macOS App → Backend API → AI Provider → Backend → macOS App
```
- Требует регистрации
- Синхронизация промптов
- Лимиты использования
- Статистика

### 3. Hybrid Mode (backend + user's API key)
```
macOS App → Backend API (for prompts/stats)
          ↓
          → AI Provider (with user's API key)
```
- Регистрация для синхронизации
- Собственный API ключ
- Без лимитов

## Безопасность

### macOS App
- API ключи в Keychain (планируется)
- Местное хранение настроек (UserDefaults)
- Требует accessibility permissions
- Sandbox отключен (для работы с текстом)

### Backend
- JWT аутентификация
- bcrypt для паролей
- Rate limiting
- CORS настройки
- Helmet для безопасности headers

## База данных

### MongoDB Collections

#### users
```javascript
{
  _id: ObjectId,
  email: String,
  password: String (hashed),
  tier: String ('free' | 'pro'),
  apiKeys: {
    openai: String?,
    grok: String?,
    deepseek: String?
  },
  preferences: {
    defaultModel: String,
    selectedProvider: String
  },
  createdAt: Date,
  lastLogin: Date
}
```

#### prompts
```javascript
{
  _id: ObjectId,
  userId: ObjectId?, // null for system prompts
  name: String,
  description: String?,
  template: String,
  hotkey: String?,
  category: String,
  isSystem: Boolean,
  createdAt: Date,
  updatedAt: Date
}
```

#### usages
```javascript
{
  _id: ObjectId,
  userId: ObjectId,
  date: Date,
  count: Number,
  provider: String,
  model: String,
  tokensUsed: Number
}
```

### Indexes
- `users`: email (unique)
- `prompts`: userId, isSystem
- `usages`: userId + date (compound), userId, date

## Масштабирование

### Горизонтальное масштабирование
- Backend: Несколько инстансов за load balancer
- MongoDB: Replica sets
- Redis для сессий (в будущем)

### Кэширование
- Системные промпты в памяти
- API responses (планируется)
- Redis для распределенного кэша

### Производительность
- Connection pooling для MongoDB
- Компрессия ответов (gzip)
- CDN для статики (в будущем)

## Мониторинг

### Backend
- PM2 для процессов
- Logs в файлы + rotation
- Sentry для ошибок (опционально)

### macOS App
- Console.app для логов
- Crashlytics (планируется)

## Будущие улучшения

1. **WebSocket** для real-time updates
2. **Redis** для кэширования и сессий
3. **GraphQL** как альтернатива REST
4. **Team collaboration** - совместная работа
5. **Cloud sync** - синхронизация через iCloud
6. **iOS app** - версия для iOS
7. **Browser extension** - расширение для браузеров
8. **Voice input** - голосовой ввод
9. **File processing** - обработка файлов
10. **Workflow automation** - автоматизация рабочих процессов
