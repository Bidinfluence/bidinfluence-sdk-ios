# SKAdNetwork & Consent

Internal reference for attribution and privacy stubs.

---

## SKAdNetwork

### Initialization

SKAdNetwork is initialized when:
```swift
BidinfluenceSDK.initialize(config: SDKConfig.Builder()
    .enableSKAdNetwork(true)
    ...
    .build())
```

Default `initialize()` enables SKAdNetwork with conversion value `1`.

### Manager

**File:** `bidinfluenceSdk/Core/SKAdNetworkManager.swift`

| Capability | Description |
|------------|-------------|
| `register()` | Calls `SKAdNetwork.registerAppForAdNetworkAttribution()` (iOS 14+) |
| `updateConversionValue(_:)` | Updates 0–63, monotonic increase only |
| `getSKAdNetworkIDs()` | Reads `SKAdNetworkItems` from host Info.plist |
| Response parsing | v2.15 and v2.16 JSON formats |

### Conversion tracking

**File:** `bidinfluenceSdk/Core/ConversionTracker.swift`

Predefined values (examples):
- Ad impression: +1
- Ad click: +2
- First purchase: +10
- Subscription: +15

Exposed via `BidinfluenceSDK.trackAdImpression()`, `trackFirstPurchase()`, etc.

### In ad requests

When enabled, `URLBuilder` repeats `skadnet` query params for each ID from publisher app's Info.plist.

Image/native responses may contain SKAdNetwork signature JSON — parsed and logged by manager.

### Publisher requirements

Host app must include **`SKAdNetworkItems`** in Info.plist with all required network IDs. SDK reads publisher plist, not its own.

Debug: `BidinfluenceSDK.debugInfoPlistStructure()`

---

## Consent

**Files:** `ConsentManager.swift`, `SDKConfig.swift`, `BidinfluenceSDK.swift`

The SDK does **not** present a CMP. It reads IAB strings that Google UMP, AppLovin MAX, and other CMPs write to `UserDefaults.standard` on **every** ad request, and applies optional `SDKConfig` overrides (explicit values win).

### IAB keys (`UserDefaults.standard` only)

Do not use a custom `UserDefaults` suite. UMP/MAX write here:

| Key | Type | Maps to |
|-----|------|---------|
| `IABTCF_TCString` | `String?` | `gdpr_consent` |
| `IABTCF_gdprApplies` | `Int` / `NSNumber` / `Bool` via `object(forKey:)` | `gdpr` `"1"` / `"0"` |
| `IABUSPrivacy_String` | `String?` | `us_privacy` |

### Public overrides (`SDKConfig` / `BidinfluenceSDK`)

Mutable after `initialize`, before `loadAd`:

| API | Query param |
|-----|-------------|
| `gdpr` / `setGdpr` | `gdpr` |
| `hasUserConsent` / `setHasUserConsent` | Implies `gdpr=1` when `false` and no TCF string |
| `gdprConsent` / `setGdprConsent` | `gdpr_consent` |
| `usPrivacy` / `setUsPrivacy` | `us_privacy` |
| `doNotSell` / `setDoNotSell` | Gates IDFA; USP 3rd character `Y` also means do-not-sell |
| `coppa` / `isAgeRestrictedUser` | `coppa` |

### IDFA gating

`ifa` is omitted (never sent as `00000000-0000-0000-0000-000000000000`) when any of:

1. ATT is not `.authorized` (iOS 14+)
2. `coppa` / `isAgeRestrictedUser` is true
3. GDPR applies and (`hasUserConsent == false` or no TCF string)
4. `doNotSell == true` or `us_privacy` 3rd character is `Y`

### CMP UI stub

`requestConsentInfoUpdate` / `showConsentForm` remain placeholders (auto-grant). Host apps should use UMP or a mediation CMP; the Direct SDK will pick up the stored IAB keys.

---

## Privacy query parameters

**File:** `ConsentManager` → `URLBuilder`

Sent on ad requests when known:
- `gdpr`, `gdpr_consent` (when a TCF string exists)
- `us_privacy` (when a USP string exists)
- `ccpa` (when `IABCCPA_Consent` exists), `coppa` (always `"0"` or `"1"`)
- `dnt`; `ifa` only when gating allows a real IDFA

Source: `UserDefaults.standard` IAB keys, then `SDKConfig` overrides.

---

## iOS version fallbacks

`SKAdNetworkManagerLegacy` and `ConversionTrackerLegacy` provide no-op stubs for iOS < 14 with log messages.

---

## Testing

Internal views (may be excluded from framework build):
- `bidinfluenceSdk/Tests/SKAdNetworkTestView.swift`
- `bidinfluenceSdk/Tests/ConsentTestView.swift`

Test app calls `BidinfluenceSDK.requestConsentInfoUpdate(callback:)` in `TestAppRootView`.
