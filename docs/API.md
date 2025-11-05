# Promptix API Documentation

Base URL: `http://localhost:3000/api` (development) или `https://api.yourdomain.com/api` (production)

## Authentication

Большинство эндпоинтов требуют JWT токен в заголовке:
```
Authorization: Bearer YOUR_JWT_TOKEN
```

## Endpoints

### Authentication

#### Register
Регистрация нового пользователя.

```http
POST /api/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response (201):**
```json
{
  "message": "User registered successfully",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "507f1f77bcf86cd799439011",
    "email": "user@example.com",
    "tier": "free"
  }
}
```

#### Login
Вход в систему.

```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "507f1f77bcf86cd799439011",
    "email": "user@example.com",
    "tier": "free"
  }
}
```

#### Get Profile
Получить профиль текущего пользователя.

```http
GET /api/auth/profile
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200):**
```json
{
  "user": {
    "id": "507f1f77bcf86cd799439011",
    "email": "user@example.com",
    "tier": "free",
    "preferences": {
      "defaultModel": "auto",
      "selectedProvider": "auto"
    },
    "hasApiKeys": {
      "openai": true,
      "grok": false,
      "deepseek": false
    }
  }
}
```

#### Update API Keys
Обновить API ключи пользователя.

```http
PUT /api/auth/api-keys
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json

{
  "openai": "sk-...",
  "grok": "xai-...",
  "deepseek": "sk-..."
}
```

**Response (200):**
```json
{
  "message": "API keys updated successfully"
}
```

#### Update Preferences
Обновить предпочтения пользователя.

```http
PUT /api/auth/preferences
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json

{
  "defaultModel": "gpt-4",
  "selectedProvider": "openai"
}
```

**Response (200):**
```json
{
  "message": "Preferences updated successfully"
}
```

### Prompts

#### Get All Prompts
Получить все промпты (пользовательские + системные).

```http
GET /api/prompts
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200):**
```json
{
  "prompts": [
    {
      "id": "507f1f77bcf86cd799439011",
      "name": "Translate to English",
      "description": "Translate selected text to English",
      "template": "Translate the following text to English:\n\n{selected_text}",
      "hotkey": "⌘⇧T",
      "category": "translation",
      "isSystem": true,
      "createdAt": "2025-01-01T10:00:00.000Z",
      "updatedAt": "2025-01-01T10:00:00.000Z"
    }
  ]
}
```

#### Get Prompt by ID
Получить конкретный промпт.

```http
GET /api/prompts/:id
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200):**
```json
{
  "prompt": {
    "id": "507f1f77bcf86cd799439011",
    "name": "Translate to English",
    "description": "Translate selected text to English",
    "template": "Translate the following text to English:\n\n{selected_text}",
    "hotkey": "⌘⇧T",
    "category": "translation",
    "isSystem": true
  }
}
```

#### Create Prompt
Создать новый промпт.

```http
POST /api/prompts
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json

{
  "name": "My Custom Prompt",
  "description": "Description of my prompt",
  "template": "Do something with: {selected_text}",
  "hotkey": "⌘⇧M",
  "category": "custom"
}
```

**Response (201):**
```json
{
  "message": "Prompt created successfully",
  "prompt": {
    "id": "507f1f77bcf86cd799439012",
    "name": "My Custom Prompt",
    "description": "Description of my prompt",
    "template": "Do something with: {selected_text}",
    "hotkey": "⌘⇧M",
    "category": "custom",
    "isSystem": false,
    "createdAt": "2025-01-01T12:00:00.000Z"
  }
}
```

#### Update Prompt
Обновить существующий промпт.

```http
PUT /api/prompts/:id
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json

{
  "name": "Updated Prompt Name",
  "description": "Updated description",
  "template": "Updated template: {selected_text}",
  "hotkey": "⌘⇧U",
  "category": "improvement"
}
```

**Response (200):**
```json
{
  "message": "Prompt updated successfully",
  "prompt": {
    "id": "507f1f77bcf86cd799439012",
    "name": "Updated Prompt Name",
    ...
  }
}
```

#### Delete Prompt
Удалить промпт.

```http
DELETE /api/prompts/:id
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200):**
```json
{
  "message": "Prompt deleted successfully"
}
```

#### Import Prompts
Импортировать несколько промптов.

```http
POST /api/prompts/import
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json

{
  "prompts": [
    {
      "name": "Prompt 1",
      "template": "Template 1: {selected_text}",
      "category": "custom"
    },
    {
      "name": "Prompt 2",
      "template": "Template 2: {selected_text}",
      "category": "improvement"
    }
  ]
}
```

**Response (200):**
```json
{
  "message": "Prompts imported successfully",
  "count": 2,
  "prompts": [...]
}
```

#### Export Prompts
Экспортировать все пользовательские промпты.

```http
GET /api/prompts/export/all
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200):**
```json
{
  "prompts": [
    {
      "name": "My Prompt",
      "template": "...",
      "category": "custom"
    }
  ]
}
```

### Execute

#### Execute Prompt
Выполнить промпт с AI.

```http
POST /api/execute
Authorization: Bearer YOUR_JWT_TOKEN (optional)
Content-Type: application/json

{
  "promptId": "507f1f77bcf86cd799439011",
  "selectedText": "Hello, how are you?",
  "provider": "auto",
  "model": "gpt-3.5-turbo",
  "useOwnApiKey": false,
  "apiKey": "sk-..." (required if useOwnApiKey is true)
}
```

**Parameters:**
- `promptId` (required): ID промпта
- `selectedText` (required): Выделенный текст
- `provider` (optional): "auto", "openai", "grok", "deepseek" (default: "auto")
- `model` (optional): Конкретная модель (default: выбирается автоматически)
- `useOwnApiKey` (optional): Использовать собственный API ключ (default: false)
- `apiKey` (optional): API ключ (required если useOwnApiKey = true)

**Response (200):**
```json
{
  "success": true,
  "result": "Привет, как дела?",
  "provider": "openai",
  "model": "gpt-3.5-turbo"
}
```

**Error Response (429):**
```json
{
  "error": "Daily limit exceeded",
  "limit": 10,
  "remaining": 0
}
```

#### Get Usage Statistics
Получить статистику использования.

```http
GET /api/execute/usage
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200):**
```json
{
  "daily": {
    "limit": 10,
    "used": 5,
    "remaining": 5
  },
  "history": [
    {
      "_id": {
        "date": "2025-01-01T00:00:00.000Z",
        "provider": "openai"
      },
      "count": 5,
      "tokensUsed": 1250
    }
  ]
}
```

## Error Responses

Все ошибки возвращаются в формате:

```json
{
  "error": "Error message"
}
```

### Common Status Codes

- `200` - Success
- `201` - Created
- `400` - Bad Request (validation error)
- `401` - Unauthorized (missing or invalid token)
- `404` - Not Found
- `429` - Too Many Requests (rate limit exceeded)
- `500` - Internal Server Error

## Rate Limiting

API использует rate limiting:
- 100 запросов в 15 минут на IP

## Pagination

В будущих версиях будет добавлена пагинация для списков.

## Examples

### cURL Examples

**Register:**
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

**Execute Prompt:**
```bash
curl -X POST http://localhost:3000/api/execute \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "promptId": "507f1f77bcf86cd799439011",
    "selectedText": "Hello world",
    "provider": "auto"
  }'
```

### JavaScript Examples

```javascript
// Register
const response = await fetch('http://localhost:3000/api/auth/register', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    email: 'test@example.com',
    password: 'password123',
  }),
});
const data = await response.json();
console.log(data.token);

// Execute Prompt
const executeResponse = await fetch('http://localhost:3000/api/execute', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${token}`,
  },
  body: JSON.stringify({
    promptId: '507f1f77bcf86cd799439011',
    selectedText: 'Hello world',
    provider: 'auto',
  }),
});
const result = await executeResponse.json();
console.log(result.result);
```

## Webhooks (Future)

В будущих версиях планируется добавить webhooks для уведомлений о событиях.
