# Quizzzio

Мультиплеерная викторина на Flutter с тремя режимами:
- **Hotseat** (локальная игра на одном устройстве)
- **Duel Online** (дуэль в реальном времени)
- **Editor** (пользовательские тематики и вопросы)

Дополнительно:
- таблицы лидеров
- кланы
- механика "напакостить" (например, заморозка ввода соперника)

## Текущий статус

В репозитории уже есть:
- стартовая архитектура по слоям `UI -> Data -> Firebase`
- роутинг по режимам
- базовые доменные модели (дуэли, паки, кланы, лидерборд)
- заготовка `FirebaseDuelRepository` с Firestore + Realtime Database
- **Hotseat**: локальная игра с демо-паками
- **Редактор паков**: CRUD паков и вопросов в Firestore
- **Duel (MVP)**: анонимный вход (`FirebaseAuthRepository`), выбор пака, дуэль **против бота** с вопросами из Firestore, кнопка «Напакостить» (задержка ответа бота на 3 сек)
- тема и главный экран с обновлённым визуалом

## Структура проекта

```text
lib/
  app/                 # инициализация приложения, роутинг
  core/                # тема, общие утилиты
  features/
    auth/              # Firebase Auth (анонимный вход)
    home/              # выбор режимов
    hotseat/           # локальный режим
    duel/              # дуэль (бот / позже RTDB)
    editor/            # создание вопросов/тематик
    social/            # рейтинги и кланы
```

## Firebase (обязательно перед запуском)

1. Установить FlutterFire CLI
2. Выполнить:
   - `flutterfire configure`
3. Добавить сгенерированный `lib/firebase_options.dart`
4. Инициализировать Firebase в `main.dart` через `DefaultFirebaseOptions.currentPlatform`

Сейчас в `main.dart` используется `Firebase.initializeApp()` без platform options.

## Предлагаемая схема данных

- `question_packs/{packId}`: мета пака, тематика, автор, сложность
- `question_packs/{packId}/questions/{questionId}`: вопрос, варианты, ответ, таймер
- `duel_sessions/{sessionId}` (Realtime DB): состояние матча, текущий вопрос, таймер
- `duel_sessions/{sessionId}/sabotage/{eventId}`: события "напакостить"
- `users/{userId}`: профиль, рейтинг, статистика
- `leaderboards/{seasonId}/entries/{userId}`: сезонный рейтинг
- `clans/{clanId}`: клан и агрегированная статистика

## Следующие шаги (MVP)

1. ~~Анонимная авторизация при старте~~ — сделано; опционально: привязка аккаунта (email/Google)
2. Очередь матчмейкинга и сессия дуэли **двух игроков** в Realtime Database (синхронный раунд)
3. ~~Игровой цикл дуэли~~ — есть в режиме «против бота»; перенести состояние в RTDB для онлайна
4. ~~Sabotage freeze (3 сек)~~ — базово для бота; для PvP — события в `duel_sessions/.../sabotage`
5. Leaderboard и базовый экран кланов (`features/social`)
