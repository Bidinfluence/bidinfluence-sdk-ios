# Initialization

Call `BidinfluenceSDK.initialize(config:)` once before requesting ads.

## Custom configuration

```swift
import bidinfluenceSdk

let config = SDKConfig.Builder()
    .enableLogging(true)
    .enableDebugMode(false)
    .defaultAdTimeout(30_000)
    .defaultAdPosition(.unknown)
    .baseURL(Constants.baseURL)
    .userId("your-user-id")
    .build()

BidinfluenceSDK.initialize(config: config)
```

## Default initialization

```swift
BidinfluenceSDK.initialize()
```

The parameterless initializer leaves logging **off**, uses `Constants.baseURL`, and enables SKAdNetwork with placeholder defaults. Call `.enableLogging(true)` in debug builds if you need console output.

## Builder options

| Method | Description |
|--------|-------------|
| `enableLogging(_:)` | Console logging (default `false`) |
| `gdpr(_:)` / `hasUserConsent(_:)` / `gdprConsent(_:)` | GDPR applies, consent flag, TCF string |
| `usPrivacy(_:)` / `doNotSell(_:)` | US Privacy string / do-not-sell |
| `coppa(_:)` / `isAgeRestrictedUser(_:)` | COPPA / age-restricted user |
| `enableDebugMode(_:)` | Debug query parameters on ad requests |
| `defaultAdTimeout(_:)` | Request timeout in milliseconds |
| `defaultAdPosition(_:)` | Default `AdPosition` when none is set |
| `baseURL(_:)` | Legacy GET ad endpoint base URL |
| `enableSKAdNetwork(_:)` | Enable SKAdNetwork helpers |
| `skAdNetworkId(_:)` | Optional network identifier |
| `skAdNetworkConversionValue(_:)` | Initial conversion value (0–63) |
| `openRtbPodMetadataEnabled(_:)` | Enable OpenRTB pod metadata parsing |
| `videoPodDurationValidationMode(_:)` | `.lenient` or `.strict` |
| `videoPodSkipPolicy(_:)` | Pod skip behavior |
| `videoPodContinueOnSlotError(_:)` | Continue pod after slot failure |
| `videoPodShowCounter(_:)` | Show pod slot counter in UI |
| `userId(_:)` | Publisher user id sent as `user_id` query param on ad requests |
| `autoClose(_:)` | Fullscreen video auto-dismiss after completion/skip (default: `false`) |

## OpenRTB defaults

When not overridden, the builder uses:

```swift
openRtbPodMetadataEnabled = true
videoPodDurationValidationMode = .lenient
videoPodSkipPolicy = .skipCurrentAndContinue
videoPodContinueOnSlotError = true
videoPodShowCounter = true
autoClose = false
```

Set `openRtbPodMetadataEnabled(false)` to skip OpenRTB pod logic while keeping legacy root `adm` and raw VAST XML support.

## Ad position override

```swift
BidinfluenceSDK.setAdPosition(.header)
let effective = BidinfluenceSDK.getEffectiveAdPosition()
```

## Cleanup

```swift
BidinfluenceSDK.cleanup()
```

Removes tracked banners and clears SDK configuration.
