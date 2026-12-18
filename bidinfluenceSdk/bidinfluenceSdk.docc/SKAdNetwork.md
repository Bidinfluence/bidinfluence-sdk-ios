# SKAdNetwork

Configure SKAdNetwork when building ``SDKConfig``:

```swift
let config = SDKConfig.Builder()
    .enableSKAdNetwork(true)
    .skAdNetworkId("your-network-id")
    .skAdNetworkConversionValue(1)
    .build()

BidinfluenceSDK.initialize(config: config)
```

SKAdNetwork registration and conversion updates require iOS 14+. On iOS 13, helper methods no-op when SKAdNetwork APIs are unavailable.

## Conversion tracking helpers

```swift
BidinfluenceSDK.trackAdImpression()
BidinfluenceSDK.trackAdClick()
BidinfluenceSDK.trackAppOpen()
BidinfluenceSDK.trackUserRegistration()
BidinfluenceSDK.trackFirstPurchase()
BidinfluenceSDK.trackSubscription()
BidinfluenceSDK.updateConversionValue(10)
```

Additional helpers: `trackHighValuePurchase()`, `trackRetention()`, `trackEngagement()`, and others on ``BidinfluenceSDK``.

## Status and identifiers

```swift
let status = BidinfluenceSDK.getSKAdNetworkStatus()
let available = BidinfluenceSDK.isSKAdNetworkAvailable()
let ids = BidinfluenceSDK.getSKAdNetworkIDs()
```

Add SKAdNetwork IDs to your app **Info.plist** under `SKAdNetworkItems`. The SDK reads registered IDs from the host app bundle.

## Response-driven SKAdNetwork

When ad responses include a `skadnetwork` JSON object, ``SKAdNetworkManager`` parses and processes server-provided attribution data during ad load.
