# Installation

Install **bidinfluenceSdk** version **1.0.0** using Swift Package Manager or CocoaPods.

## Requirements

- iOS **13.0+**
- Swift tools version **6.0**
- Xcode 15.0+ recommended

## Swift Package Manager

Add the package dependency:

```swift
dependencies: [
    .package(url: "https://github.com/Bidinfluence/bidinfluence-sdk-ios.git", from: "1.0.0")
]
```

Link the product **`bidinfluenceSdk`** to your app target.

The SDK depends on **GoogleInteractiveMediaAds** from **3.19.0** (Google IMA for video playback).

Import the module:

```swift
import bidinfluenceSdk
```

## CocoaPods

```ruby
platform :ios, '13.0'
use_frameworks!

target 'YourApp' do
  pod 'bidinfluenceSdk', '~> 1.0.0'
end
```

Run `pod install`, then open the `.xcworkspace`.

The podspec declares a dependency on **GoogleAds-IMA-iOS-SDK** `~> 3.19`.

## AppLovin MAX mediation

Add **bidinfluenceSdk** directly. A MAX adapter is a separate pod and is not part of this package. If an adapter already depends on `bidinfluenceSdk`, do not add a second `pod 'bidinfluenceSdk'` entry.
