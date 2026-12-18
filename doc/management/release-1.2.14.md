# Release 1.2.14 — Summary

**Version:** 1.2.14  
**Tag:** `v1.2.14`  
**Release date:** 2026-12-15  
**Focus:** IAB TCF v2.2 / US Privacy on ad requests, IDFA gating, logging default off

## Highlights

- **ConsentManager** — reads `IABTCF_TCString`, `IABTCF_gdprApplies`, and `IABUSPrivacy_String` from `UserDefaults.standard` on every ad request (Google UMP / AppLovin MAX write here; not a custom suite).
- **SDKConfig / BidinfluenceSDK** — public mutable consent fields and setters: `gdpr`, `hasUserConsent`, `gdprConsent`, `usPrivacy`, `doNotSell`, `coppa` / `isAgeRestrictedUser`. Explicit values take precedence over IAB keys. `hasUserConsent == false` without a TCF string still sends `gdpr=1`.
- **IDFA** — omit `ifa` (never send `00000000-0000-0000-0000-000000000000`) when ATT is not authorized, COPPA, GDPR applies without consent/TCF, or US do-not-sell (`doNotSell` or USP 3rd character `Y`).
- **Logging** — `enableLogging` defaults to `false` in `SDKConfig.Builder`, `Logger`, and parameterless `initialize()`. Opt in with `.enableLogging(true)` for debug builds.
- **Tests** — `ConsentManagerTests`, URLBuilder privacy/IDFA cases, `SDKConfig` logging default.

## Sign-off

- [x] Unit tests: `ConsentManagerTests`, `SDKConfigTests`, `URLBuilderTests`
- [ ] `pod lib lint bidinfluenceSdk.podspec --allow-warnings`
- [ ] Device: ATT denied → no `ifa`; COPPA / `1YYN` → no `ifa`
- [ ] CMP writes IAB keys to `UserDefaults.standard` → next ad request picks them up
