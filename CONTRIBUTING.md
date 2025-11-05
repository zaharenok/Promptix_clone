# Contributing to Promptix Clone

Спасибо за интерес к проекту! Мы рады любому вкладу в развитие Promptix Clone.

## Как внести вклад

### Reporting Bugs

Если вы нашли баг:

1. Проверьте, что баг еще не был сообщен в [Issues](https://github.com/yourusername/promptix-clone/issues)
2. Создайте новый Issue с подробным описанием:
   - Шаги для воспроизведения
   - Ожидаемое поведение
   - Актуальное поведение
   - Скриншоты (если применимо)
   - Версия macOS
   - Версия приложения

### Suggesting Features

Для предложения новых функций:

1. Проверьте, что функция еще не предложена
2. Создайте Issue с тегом "enhancement"
3. Подробно опишите функцию и её пользу

### Pull Requests

1. Fork репозитория
2. Создайте ветку для вашей функции:
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. Внесите изменения
4. Добавьте тесты (если применимо)
5. Закоммитьте изменения:
   ```bash
   git commit -m "Add some amazing feature"
   ```
6. Push в вашу ветку:
   ```bash
   git push origin feature/amazing-feature
   ```
7. Создайте Pull Request

## Стандарты кода

### Backend (JavaScript/Node.js)

- Используйте ES6+ синтаксис
- Следуйте [Airbnb JavaScript Style Guide](https://github.com/airbnb/javascript)
- Добавляйте комментарии для сложной логики
- Пишите тесты для новой функциональности

Пример:
```javascript
// Good
const getUserById = async (userId) => {
  try {
    const user = await User.findById(userId);
    return user;
  } catch (error) {
    console.error('Error fetching user:', error);
    throw error;
  }
};

// Bad
function getUser(id) {
  User.findById(id).then(user => user);
}
```

### macOS App (Swift)

- Следуйте [Swift Style Guide](https://google.github.io/swift/)
- Используйте Swift naming conventions
- Документируйте публичные API
- Используйте SwiftUI где возможно

Пример:
```swift
// Good
func executePrompt(_ prompt: Prompt, on text: String) async throws -> String {
    guard !text.isEmpty else {
        throw PromptError.emptyText
    }

    let result = try await apiService.execute(prompt: prompt, text: text)
    return result
}

// Bad
func exec(_ p: Prompt, _ t: String) -> String {
    return apiService.execute(p, t)
}
```

## Коммит Сообщения

Используйте [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add new translation prompt
fix: resolve hotkey conflict
docs: update API documentation
style: format code according to style guide
refactor: restructure prompt service
test: add tests for auth controller
chore: update dependencies
```

## Тестирование

### Backend

Запустите тесты перед созданием PR:
```bash
cd backend
npm test
```

Добавьте тесты для новой функциональности:
```javascript
describe('PromptController', () => {
  it('should create a new prompt', async () => {
    const prompt = await createPrompt({
      name: 'Test Prompt',
      template: 'Test: {selected_text}',
    });
    expect(prompt.name).toBe('Test Prompt');
  });
});
```

### macOS App

Используйте XCTest для unit тестов:
```swift
class PromptServiceTests: XCTestCase {
    func testExecutePrompt() {
        let service = PromptService()
        let result = service.execute(prompt, on: "test")
        XCTAssertNotNil(result)
    }
}
```

## Документация

- Обновляйте README.md при добавлении новых функций
- Обновляйте docs/API.md при изменении API
- Добавляйте комментарии к коду
- Создавайте примеры использования

## Review Process

1. Все PR проходят code review
2. CI должен пройти успешно
3. Требуется одобрение от maintainer
4. После одобрения PR будет смержен

## Лицензия

Внося вклад в проект, вы соглашаетесь, что ваш код будет лицензирован под MIT License.

## Вопросы?

Если у вас есть вопросы, создайте Issue с тегом "question" или свяжитесь с maintainers.

## Благодарности

Спасибо всем, кто вносит вклад в развитие проекта! 🙏
