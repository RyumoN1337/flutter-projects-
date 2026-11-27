# TaskFlow — СРС 11: Clean Architecture

Рефакторинг TaskFlow из СРС 10. Сохранены проекты, участники и роли, задачи, поиск, фильтры, сортировка, пагинация, история, отмена статуса, комментарии, вложения, корзина и статистика. Новая функция — **избранные задачи с сохранением в SQLite**. Дополнительно добавлены задержка поиска 350 мс и сетевые шаблоны задач.

Версия 1.1.0+2; проверено на Flutter 3.47.4 / Dart 3.13.3. Основная проверенная платформа — Android. Это следующая версия прежнего приложения, с тем же Android-пакетом и базой. Исходники СРС 10 оставлены отдельно.

## Запуск в Visual Studio Code

Откройте `../SRS11-TaskFlow.code-workspace` или папку проекта. Установите рекомендованные расширения Dart и Flutter, выберите Android-устройство и нажмите F5.

```powershell
flutter pub get
flutter devices
flutter run
```

Эмуляторы: `flutter emulators`, затем `flutter emulators --launch <идентификатор>`. Windows требует Visual Studio Build Tools с компонентом Desktop development with C++; сборка Windows не проверена. Web не поддерживается этой конфигурацией файлового SQLite.

## Использование

1. Создайте пользователя в «Участниках», выберите его в верхней панели.
2. Создайте проект и добавьте участников с ролями Owner / Admin / Member.
3. Создайте задачу. Исполнитель должен состоять в проекте. На одну дату ему можно назначить максимум три незавершённые задачи.
4. Откройте карточку задачи: доступны редактирование, статус, отмена, комментарии, вложения, история и избранное.
5. Добавьте задачу в избранное, затем включите соответствующий фильтр списка. Отметка сохраняется после перезапуска.
6. Кнопка облака открывает сетевые шаблоны. Выбор подставляет название в обычную форму создания задачи; сохранение проходит проверки Domain.
7. Кнопка обновления повторно загружает данные. При ошибке есть повторная попытка. Удалённые задачи доступны в «Корзине».

Основные данные работают без интернета. Шаблоны: GET `https://jsonplaceholder.typicode.com/todos?_limit=20`. Это внешний демонстрационный источник; доступность зависит от сети. Данные пользователей, проектов, задач и вложений на него не отправляются. Выбор пользователя — локальная учебная модель, не серверная авторизация.

## Дерево и назначение файлов

```text
lib/
├── main.dart                            запуск, тема, подключение AppCubit
├── components/date_format.dart          форматирование дат и времени
├── constants/labels.dart                 подписи статусов, приоритетов и ролей
├── models/
│   ├── record_dto.dart                   внутренние записи локального источника
│   └── task_template_dto.dart            проверка и чтение JSON шаблона
├── core/
│   ├── di/dependencies.dart              централизованная сборка зависимостей GetIt
│   ├── errors/failure.dart               безопасные типы ошибок
│   ├── errors/result.dart                Success<T> или Failed<T>
│   └── rest_client/rest_client.dart      HTTP, таймаут, классификация ошибок
└── src/
    ├── domain/
    │   ├── entities/entities.dart        User, Project, Task и другие сущности
    │   ├── entities/task_filter.dart     параметры поиска, фильтров и страницы
    │   ├── repositories/taskflow_repository.dart абстракции работы с данными
    │   └── usecases/                     отдельное действие в отдельном файле
    ├── data/
    │   ├── datasources/
    │   │   ├── data_exception.dart       исключения источников данных
    │   │   ├── local/
    │   │   │   ├── taskflow_local_datasource.dart запросы, наблюдение, файлы
    │   │   │   └── database/
    │   │   │       ├── schema.drift      таблицы, связи, ограничения и индексы
    │   │   │       ├── app_database.dart открытие SQLite и миграции
    │   │   │       └── app_database.g.dart сгенерированный код Drift
    │   │   └── remote/task_template_remote_datasource.dart получение DTO из API
    │   ├── mapper/
    │   │   ├── entity_mapper.dart        DTO → Entity
    │   │   ├── entity_writer.dart        Entity → значения для сохранения
    │   │   └── failure_mapper.dart       DataException → Failure
    │   └── repositories/taskflow_repository_impl.dart реализация абстракций Domain
    └── presentation/
        ├── bloc/
        │   ├── app_cubit.dart            действия пользователя, фильтры, вызовы UseCase
        │   └── resource_cubit.dart       состояния загрузки и подписки
        ├── pages/home_page.dart         пять разделов и карточка задачи
        └── widgets/
            ├── forms.dart               формы пользователей, проектов, задач, ролей
            ├── resource_view.dart       загрузка, ошибка, результат и повтор
            └── template_dialog.dart     выбор сетевого шаблона
```

`test/` — проверки и исторические схемы; `reports/` — результаты и снимок Android; `android/` и `windows/` — платформенные проекты; `.vscode/` — настройки запуска; `pubspec.yaml` — версия и зависимости; `pubspec.lock` — точные версии пакетов; `analysis_options.yaml` — правила проверки кода.

`app_database.g.dart` не редактируется вручную. После изменения схемы:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

## Связь слоёв на примере избранного

```text
Кнопка → AppCubit → ToggleFavorite → абстрактный Repository
→ TaskFlowRepositoryImpl → LocalDataSource → SQLite tasks.is_favorite
→ обновлённая запись → Entity Task → ResourceCubit → экран
```

Domain знает сущности, абстракции и чистые Dart-типы Failure/Result. Он не импортирует Flutter, HTTP, Drift или Presentation. Presentation зависит от Domain. Data реализует договоры Domain и переводит DTO в Entity. Модуль DI соединяет конкретные реализации при запуске.

Порядок регистрации GetIt: база/HTTP → источники → репозитории → правила/UseCase → Cubit. Экраны не создают репозитории, Cubit не создаёт источники.

### UseCase: одно бизнес-действие на файл

| Группа | Файлы |
|---|---|
| Пользователи | save_user, delete_user, watch_users |
| Проекты | save_project, delete_project, watch_projects |
| Участие и роли | add_member, change_role, remove_member, watch_members, get_member_choices |
| Задачи | save_task, get_task, watch_tasks, watch_task_count, watch_task_details |
| Статус и история | set_task_status, undo_task_status, watch_history |
| Корзина | trash_task, restore_task, purge_task |
| Избранное | toggle_favorite |
| Комментарии | add_comment, delete_comment, watch_comments |
| Вложения | attach_file, delete_attachment, watch_attachments |
| Статистика | watch_totals, watch_priority_stats, watch_assignee_stats, watch_project_stats |
| Сеть | load_templates |

Все перечисленные файлы имеют расширение `.dart`. `save` — сохранить, `delete` — удалить, `watch` — наблюдать изменения, `get` — получить, `add` — добавить. `task_rules.dart` содержит общие бизнес-проверки и запись истории; `observe.dart` переводит поток в Result; `usecases.dart` собирает экспорты.

## Соответствие требованиям СРС 11

| Требование | Реализация |
|---|---|
| Рефакторинг прежнего приложения | Пять прежних разделов, прежний package ID, миграции, регрессионные тесты |
| Entity / Repository / UseCase | domain/entities, domain/repositories, 34 отдельных UseCase |
| Независимый Domain | Нет внешних библиотек хранения/сети/Flutter; проверка импортов тестом |
| Remote и Local DataSource | Отдельные источники HTTP-шаблонов и SQLite/файлов |
| DTO → Entity, без DTO в UI | models + data/mapper; тест преобразования и импортов |
| State Management | AppCubit и ResourceCubit на flutter_bloc |
| Loading / Success / Error / Empty | Loading / Loaded / ResourceError / Empty |
| Повторная загрузка | Кнопка обновления, повтор при ошибке |
| Нет лишних запросов | Ресурсы повторно используются по ключу, одинаковые текущие команды объединяются, debounce поиска |
| Dependency Injection | GetIt в core/di/dependencies.dart; зависимости подменяются в тестах |
| Централизованные ошибки | DataException → Failure → Result → безопасное сообщение / состояние |
| Новая функция | Избранное через все слои, сохранение в SQLite, тест перезапуска |

### Ошибки

| Ситуация | Результат |
|---|---|
| Нет сети / таймаут | NetworkFailure |
| HTTP 500 и другие 5xx | ServerFailure |
| HTTP 401 / 403 | UnauthorizedFailure |
| HTTP 400 / 422, нарушение правил | ValidationFailure |
| Пустой список | Empty |
| SQLite / файловая ошибка | StorageFailure |
| Неизвестная ошибка / некорректный ответ | UnknownFailure |

Технический текст исключений не выводится пользователю. HTTP-ошибки проверяются воспроизводимо через MockClient. Подписки закрываются вместе с Cubit. Повторная отрисовка виджета не создаёт новую загрузку того же ресурса.

## Хранение и обновление базы

Android: `/data/user/0/kz.taskflow.taskflow/files/taskflow.sqlite`, приватная папка приложения. Вложения копируются в локальное хранилище. Закрытие приложения сохраняет данные; удаление приложения или очистка данных может удалить их.

Версия схемы **3**: переход с v2 добавляет `is_favorite` со значением 0 и индекс; с v1 сначала добавляется прежнее поле приоритета. Таблицы не пересоздаются. Обновление APK сохраняет базу. Перед проверкой создана отдельная резервная копия, пользовательские базы в архив исходников не включаются.

## Проверки

```powershell
flutter analyze
flutter test --reporter expanded
flutter build apk --debug
```

Пройдено 60 тестов. Анализатор не нашёл проблем. APK собран и запущен на Android-эмуляторе. Подробности: [reports/VERIFICATION.md](reports/VERIFICATION.md).

`reports/benchmark.sqlite` содержит искусственный набор для измерений: 1000 пользователей, 100 проектов, 10000 задач. Это отдельная тестовая база, не база приложения пользователя.
