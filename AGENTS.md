# Інструкції для агента (Dose)

Мобільний застосунок на Flutter (Dart 3.14 / Flutter 3.50) для нагадувань про прийом ліків і БАДів.

## Синхронізація між агентами (Claude, Gemini, Артем)

Перед будь-якою задачею прочитай **[docs/sync/README.md](docs/sync/README.md)**, потім нові записи в `docs/sync/INBOX.md` (нижче твого останнього запису) і чинні рішення в `docs/sync/DECISIONS.md`. Пропозиції, питання і незгоду пиши в `INBOX.md`, а не на дошку Miro.

## Ключові документи
- Специфікація: `docs/SPEC.md`
- Дизайн-система: `design-system/MASTER.md`
- Довідник сумісності й продуктів: `assets/interactions.json` (кожен запис і правило повинні посилатися на відомі речовини та мати джерела)

## Обов'язкові обмеження
- **Дві збірки Android (`app.dose.reminder`):**
  - `play` — для Google Play, **суворо без доступу до інтернету**.
  - `github` — APK для GitHub Releases із перевіркою оновлень.
- **Синхронізація версій:** `pubspec.yaml` і `lib/version.dart` мають завжди містити однакову версію (перевіряється в CI). Зміна `lib/version.dart` у `main` сама створює реліз.
- **Секрети:** ніколи не комітити та не змінювати ключі в `signing/`.

## Команди перевірки
- Після змін у `lib/data/database.dart`: `dart run build_runner build`
- Після змін у `lib/l10n/*.arb`: `flutter gen-l10n`
- Обов'язково перед завершенням: `flutter analyze` та `flutter test`
