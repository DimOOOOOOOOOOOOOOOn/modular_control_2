# Модульний контроль 2 — Flutter Advanced

**Дисципліна:** Програмування для мобільних платформ  
**Змістовий модуль:** Flutter Advanced (Теми 9–12)

---

## 📋 Структура проєкту

```
lib/
├── main.dart                    # Головний файл, меню з 4 завдань
├── task1_settings_service.dart  # Завдання 1 — SharedPreferences
├── task2_task_database.dart     # Завдання 2 — SQLite CRUD
├── task3_post_api_client.dart   # Завдання 3 — REST API
└── task4_calculator_widget.dart # Завдання 4 — Calculator + Widget

test/
└── task4_calculator_test.dart   # Unit тести + Widget тести
```

---

## 🚀 Як запустити

### Вимоги
- Flutter SDK >= 3.0.0
- Windows / macOS / Linux

### Встановити залежності
```bash
flutter pub get
```

### Запустити додаток (Windows desktop — всі 4 завдання)
```bash
flutter run -d windows
```

### Запустити у Chrome (завдання 1, 3, 4 — sqflite не підтримує веб)
```bash
flutter run -d chrome
```

### Запустити тести
```bash
flutter test test/task4_calculator_test.dart --reporter expanded
```

---

## 📱 Завдання

### Завдання 1 — SharedPreferences (`task1_settings_service.dart`)

Клас `SettingsService` для збереження налаштувань додатку:

| Метод | Опис |
|---|---|
| `saveTheme(bool isDark)` | Зберігає вибір теми |
| `loadTheme()` | Повертає `Future<bool>`, default: `false` |
| `saveLanguage(String lang)` | Зберігає мову ('uk', 'en') |
| `loadLanguage()` | Повертає `Future<String>`, default: `'uk'` |
| `saveLastLogin(DateTime date)` | Зберігає дату як ISO 8601 |
| `loadLastLogin()` | Повертає `Future<DateTime?>`, null якщо не було входу |
| `clearAll()` | Очищує всі збережені дані |

### Завдання 2 — SQLite CRUD (`task2_task_database.dart`)

Клас `TaskDatabase` для управління задачами:

| Метод | Опис |
|---|---|
| `initDb()` | Ініціалізує БД, створює таблицю tasks |
| `addTask(String title)` | Додає задачу (isDone=0, createdAt=now) |
| `getAllTasks()` | Повертає всі задачі |
| `toggleTask(int id, bool isDone)` | Змінює статус виконання |
| `deleteTask(int id)` | Видаляє задачу |
| `getActiveTasks()` | Повертає невиконані задачі |

Таблиця: `id INTEGER PK AUTOINCREMENT, title TEXT, isDone INTEGER, createdAt TEXT`

### Завдання 3 — REST API (`task3_post_api_client.dart`)

Клас `PostApiClient` для роботи з `jsonplaceholder.typicode.com`:

| Метод | HTTP | Опис |
|---|---|---|
| `getPosts()` | GET /posts | 100 постів |
| `getPostById(int id)` | GET /posts/{id} | Один пост |
| `createPost(String title, String body, int userId)` | POST /posts | Створити пост |
| `deletePost(int id)` | DELETE /posts/{id} | true якщо HTTP 200 |

Всі методи обробляють помилки через `ApiException(String message, int? statusCode)`.

### Завдання 4 — Тести (`test/task4_calculator_test.dart`)

**Unit тести (8 шт.) — `group('Calculator — unit тести')`:**
- Додавання двох додатних чисел
- Додавання від'ємних чисел
- Додавання від'ємного і додатного числа
- Віднімання
- Множення
- Ділення
- Ділення на нуль → `ArgumentError`
- Множення на нуль

**Widget тести (3 шт.) — `group('CalculatorWidget — widget тести')`:**
- Два TextField та кнопка існують на екрані
- Після введення чисел і натискання кнопки — результат
- Порожні поля показують помилку

---

## 📦 Залежності

```yaml
dependencies:
  shared_preferences: ^2.2.2
  sqflite: ^2.3.2
  sqflite_common_ffi: ^2.3.3
  path: ^1.9.0
  http: ^1.2.1
```
