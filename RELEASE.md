# Реліз iOS SDK (`bidinfluenceSdk`) — чеклист і пуш

**Внутрішня документація для команди:** [`doc/README.md`](doc/README.md)

Поточна версія в репозиторії зазначена в:

- `bidinfluenceSdk/Core/Constants.swift` → `Constants.sdkVersion`
- `bidinfluenceSdk.podspec` → `spec.version`
- `README.md` (приклади SPM/CocoaPods)
- анонс у секції **Changelog** в `README.md`

Тег у Git має збігатися з підом: **`v{VERSION}`**, наприклад **`v1.0.0`** (поле `:tag => "v#{spec.version}"` у podspec).

---

## Перед релізом

1. Збірка в Xcode: схема **`bidinfluenceSdk`** (+ за потреби **`testApp-ios`**) під **Simulator** і/або пристрій.
2. Переконатися, що **`pod install`** у репозиторії проходить (якщо використовується workspace з Pods).
3. Лінт podspec (локально):
   ```bash
   cd bidinfluence-sdk-ios
   pod spec lint bidinfluenceSdk.podspec --allow-warnings --verbose
   ```
   При помилках мережі/залежностей іноді допомагає `--skip-import-validation` лише як тимчасовий workaround; для релізу краще усунути причину.

---

## Git: коміт і тег

1. Перевірити диф — **не комітити** `build/`, `.build/`, `.swiftpm/`, `Pods/` (якщо не оновлювали навмисно), `DerivedData/`, `.derivedData*`, `__MACOSX/`, `.DS_Store`, `xcuserdata/`, `*.xcuserstate`, `.git/`.

### Чистий source archive (без build/Pods)

Для релізного ZIP або перевірки вмісту репозиторію:

```bash
cd bidinfluence-sdk-ios
git archive --format=zip --prefix=bidinfluence-sdk-ios/ HEAD \
  -o bidinfluence-sdk-ios-source.zip
```

Або експорт каталогу з виключеннями:

```bash
tar -czf bidinfluence-sdk-ios-source.tar.gz \
  --exclude='.git' \
  --exclude='.build' \
  --exclude='build' \
  --exclude='Pods' \
  --exclude='DerivedData' \
  --exclude='.derivedData*' \
  --exclude='__MACOSX' \
  --exclude='.DS_Store' \
  --exclude='xcuserdata' \
  --exclude='.swiftpm' \
  .
```

2. Закомітити (повідомлення на кшталт: `release: BidinfluenceSDK 1.0.0`).
3. Створити анотований тег:
   ```bash
   git tag -a v1.0.0 -m "BidinfluenceSDK 1.0.0"
   ```
4. Пушнути гілку і теги:
   ```bash
   git push origin main
   git push origin v1.0.0
   ```
   (замість `main` — ваша основна гілка релізів)

Після push тегу **`v1.0.0`** GitHub Actions (`.github/workflows/publish.yml`) автоматично опублікує CocoaPods + створить GitHub Release.

---

## Swift Package Manager (SPM)

Після того як тег **`v1.0.0`** з’явився на **`https://github.com/Bidinfluence/bidinfluence-sdk-ios`**, SPM-клієнти знайдуть версію за semver тегами. Нові інтеграції роблять `from: "1.0.0"` або вибирають версію в Xcode **Add Package**.

Нічого додатково пушити для trunk SPM не потрібно — достатньо тегу на репозиторії.

---

## CocoaPods (`pod trunk push`)

Машина, з якої пушиться Trunk, повинна бути авторизована:

```bash
pod trunk register YOU@DOMAIN.com 'Your Name'
# підтвердити посилання з листа, потім:
pod trunk me
```

Публікація (якщо CI не спрацював):

```bash
cd bidinfluence-sdk-ios
pod trunk push bidinfluenceSdk.podspec
```

Примітка:

- Podspec вказує `spec.source.tag => v1.0.0` — цей тег **має існувати** у remote на момент `pod trunk push`.

---

## GitHub Release (рекомендовано)

У вебінтерфейсі репозиторію: **Releases → Draft a new release** → Tag **`v1.0.0`**, опис з пунктів Changelog для **1.0.0** (або дочекатися auto-release від Actions).

---

## Після релізу

- Оновити podspec адаптера AppLovin, якщо потрібна явна нижня межа (`BidinfluenceSDK ~> 1.0`).
- Перевірити кеш CocoaPods CDN через кілька хвилин: `pod search BidinfluenceSDK`.
