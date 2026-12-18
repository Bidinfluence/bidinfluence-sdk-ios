import Foundation
import Testing
@testable import bidinfluenceSdk

enum PrivacyDefaultsIsolation {
    static let lock = NSLock()

    static func withCleanIABDefaults(_ body: () -> Void) {
        lock.lock()
        defer { lock.unlock() }
        let defaults = UserDefaults.standard
        let keys = [
            ConsentManager.iabTCFConsentStringKey,
            ConsentManager.iabTCFGdprAppliesKey,
            ConsentManager.iabUSPrivacyStringKey,
            ConsentManager.iabCCPAConsentKey
        ]
        let saved: [(String, Any?)] = keys.map { ($0, defaults.object(forKey: $0)) }
        keys.forEach { defaults.removeObject(forKey: $0) }
        defer {
            for (key, value) in saved {
                if let value {
                    defaults.set(value, forKey: key)
                } else {
                    defaults.removeObject(forKey: key)
                }
            }
            ConsentManager.resetTestHooks()
        }
        body()
    }
}

@Suite(.serialized)
struct ConsentManagerTests {

    private let fakeIDFA = "E621E1F8-C36C-495A-93FC-0C247A3E6E5F"

    @Test func readsIABKeysFromUserDefaultsStandard() {
        withCleanIABDefaults {
            UserDefaults.standard.set("CPtestconsentstring", forKey: ConsentManager.iabTCFConsentStringKey)
            UserDefaults.standard.set(1, forKey: ConsentManager.iabTCFGdprAppliesKey)
            UserDefaults.standard.set("1NNN", forKey: ConsentManager.iabUSPrivacyStringKey)

            allowTracking()
            let signals = ConsentManager.resolve(config: SDKConfig.Builder().build())

            #expect(signals.gdpr == "1")
            #expect(signals.gdprConsent == "CPtestconsentstring")
            #expect(signals.usPrivacy == "1NNN")
            #expect(signals.coppa == "0")
            #expect(signals.shouldSendIDFA == true)
            #expect(signals.ifa == fakeIDFA)
        }
    }

    @Test func parsesGdprAppliesFromIntBoolAndNSNumber() {
        #expect(ConsentManager.parseGdprApplies(1) == true)
        #expect(ConsentManager.parseGdprApplies(0) == false)
        #expect(ConsentManager.parseGdprApplies(true) == true)
        #expect(ConsentManager.parseGdprApplies(false) == false)
        #expect(ConsentManager.parseGdprApplies(NSNumber(value: 1)) == true)
        #expect(ConsentManager.parseGdprApplies(NSNumber(value: 0)) == false)
        #expect(ConsentManager.parseGdprApplies(NSNumber(value: true)) == true)
        #expect(ConsentManager.parseGdprApplies("1") == true)
        #expect(ConsentManager.parseGdprApplies("0") == false)
        #expect(ConsentManager.parseGdprApplies("true") == true)
        #expect(ConsentManager.parseGdprApplies(nil) == nil)
        #expect(ConsentManager.parseGdprApplies("nope") == nil)
    }

    @Test func readsGdprAppliesFalseFromUserDefaults() {
        withCleanIABDefaults {
            UserDefaults.standard.set(0, forKey: ConsentManager.iabTCFGdprAppliesKey)
            UserDefaults.standard.set("CPxxx", forKey: ConsentManager.iabTCFConsentStringKey)

            let signals = ConsentManager.resolve(config: SDKConfig.Builder().build())
            #expect(signals.gdpr == "0")
            #expect(signals.gdprConsent == "CPxxx")
        }
    }

    @Test func sdkConfigOverridesUserDefaults() {
        withCleanIABDefaults {
            UserDefaults.standard.set("STORED_TC", forKey: ConsentManager.iabTCFConsentStringKey)
            UserDefaults.standard.set(1, forKey: ConsentManager.iabTCFGdprAppliesKey)
            UserDefaults.standard.set("1YNN", forKey: ConsentManager.iabUSPrivacyStringKey)

            allowTracking()
            let config = SDKConfig.Builder()
                .gdpr(false)
                .gdprConsent("OVERRIDE_TC")
                .usPrivacy("1NNN")
                .coppa(false)
                .build()

            let signals = ConsentManager.resolve(config: config)
            #expect(signals.gdpr == "0")
            #expect(signals.gdprConsent == "OVERRIDE_TC")
            #expect(signals.usPrivacy == "1NNN")
            #expect(signals.shouldSendIDFA == true)
            #expect(signals.ifa == fakeIDFA)
        }
    }

    @Test func explicitHasUserConsentFalseWithoutTCFImpliesGdprApplies() {
        withCleanIABDefaults {
            allowTracking()
            let config = SDKConfig.Builder()
                .hasUserConsent(false)
                .build()

            let signals = ConsentManager.resolve(config: config)
            #expect(signals.gdpr == "1")
            #expect(signals.gdprConsent == nil)
            #expect(signals.shouldSendIDFA == false)
            #expect(signals.ifa == nil)
        }
    }

    @Test func dynamicSDKConfigMutationIsPickedUpOnNextResolve() {
        withCleanIABDefaults {
            allowTracking()
            let config = SDKConfig.Builder()
                .gdpr(true)
                .gdprConsent("CPinitial")
                .build()

            var signals = ConsentManager.resolve(config: config)
            #expect(signals.gdprConsent == "CPinitial")
            #expect(signals.shouldSendIDFA == true)

            config.hasUserConsent = false
            config.gdprConsent = nil
            signals = ConsentManager.resolve(config: config)
            #expect(signals.gdpr == "1")
            #expect(signals.gdprConsent == nil)
            #expect(signals.shouldSendIDFA == false)
            #expect(signals.ifa == nil)
        }
    }

    @Test func bidinfluenceSDKSettersUpdateLiveConfiguration() {
        withCleanIABDefaults {
            allowTracking()
            BidinfluenceSDK.cleanup()
            BidinfluenceSDK.initialize(config: SDKConfig.Builder().build())
            defer { BidinfluenceSDK.cleanup() }

            BidinfluenceSDK.setHasUserConsent(false)
            BidinfluenceSDK.setCoppa(true)
            BidinfluenceSDK.setUsPrivacy("1YYN")
            BidinfluenceSDK.setDoNotSell(true)

            let live = BidinfluenceSDK.getConfiguration()
            #expect(live?.hasUserConsent == false)
            #expect(live?.coppa == true)
            #expect(live?.isAgeRestrictedUser == true)
            #expect(live?.usPrivacy == "1YYN")
            #expect(live?.doNotSell == true)

            let signals = ConsentManager.resolve()
            #expect(signals.gdpr == "1")
            #expect(signals.coppa == "1")
            #expect(signals.shouldSendIDFA == false)
        }
    }

    @Test func suppressesIDFAWhenCoppaTrue() {
        withCleanIABDefaults {
            allowTracking()
            let config = SDKConfig.Builder()
                .isAgeRestrictedUser(true)
                .build()
            let signals = ConsentManager.resolve(config: config)
            #expect(signals.coppa == "1")
            #expect(signals.shouldSendIDFA == false)
            #expect(signals.ifa == nil)
            #expect(signals.dnt == "1")
        }
    }

    @Test func suppressesIDFAWhenDoNotSellTrue() {
        withCleanIABDefaults {
            allowTracking()
            let config = SDKConfig.Builder()
                .doNotSell(true)
                .build()
            let signals = ConsentManager.resolve(config: config)
            #expect(signals.shouldSendIDFA == false)
            #expect(signals.ifa == nil)
        }
    }

    @Test func suppressesIDFAWhenUSPrivacyThirdCharacterIsY() {
        withCleanIABDefaults {
            allowTracking()
            UserDefaults.standard.set("1YYN", forKey: ConsentManager.iabUSPrivacyStringKey)
            let signals = ConsentManager.resolve(config: SDKConfig.Builder().build())
            #expect(ConsentManager.usPrivacyIndicatesDoNotSell("1YYN") == true)
            #expect(signals.shouldSendIDFA == false)
            #expect(signals.ifa == nil)
        }
    }

    @Test func suppressesIDFAWhenATTUnauthorized() {
        withCleanIABDefaults {
            ConsentManager.trackingAuthorizedProvider = { false }
            ConsentManager.advertisingIdentifierProvider = { fakeIDFA }
            let signals = ConsentManager.resolve(config: SDKConfig.Builder().build())
            #expect(signals.shouldSendIDFA == false)
            #expect(signals.ifa == nil)
            #expect(signals.dnt == "1")
        }
    }

    @Test func neverSendsZeroedIDFA() {
        withCleanIABDefaults {
            ConsentManager.trackingAuthorizedProvider = { true }
            ConsentManager.advertisingIdentifierProvider = { ConsentManager.zeroedIDFA }
            let signals = ConsentManager.resolve(config: SDKConfig.Builder().build())
            #expect(signals.ifa == nil)
        }
    }

    @Test func sendsIDFAWhenAuthorizedAndNoPrivacyBlocks() {
        withCleanIABDefaults {
            allowTracking()
            UserDefaults.standard.set(0, forKey: ConsentManager.iabTCFGdprAppliesKey)
            let signals = ConsentManager.resolve(config: SDKConfig.Builder().build())
            #expect(signals.shouldSendIDFA == true)
            #expect(signals.ifa == fakeIDFA)
            #expect(signals.dnt == "0")
            #expect(signals.coppa == "0")
        }
    }

    @Test func gdprAppliesWithoutConsentStringSuppressesIDFA() {
        withCleanIABDefaults {
            allowTracking()
            UserDefaults.standard.set(1, forKey: ConsentManager.iabTCFGdprAppliesKey)
            let signals = ConsentManager.resolve(config: SDKConfig.Builder().build())
            #expect(signals.gdpr == "1")
            #expect(signals.gdprConsent == nil)
            #expect(signals.shouldSendIDFA == false)
            #expect(signals.ifa == nil)
        }
    }

    @Test func enableLoggingDefaultsToFalse() {
        let config = SDKConfig.Builder().build()
        #expect(config.enableLogging == false)
        Logger.configure(from: config)
        #expect(Logger.isEnabled == false)

        let enabled = SDKConfig.Builder().enableLogging(true).build()
        #expect(enabled.enableLogging == true)
        Logger.configure(from: enabled)
        #expect(Logger.isEnabled == true)
        Logger.setLoggingEnabled(false)
    }

    // MARK: - Helpers

    private func allowTracking() {
        ConsentManager.trackingAuthorizedProvider = { true }
        ConsentManager.advertisingIdentifierProvider = { fakeIDFA }
    }

    private func withCleanIABDefaults(_ body: () -> Void) {
        PrivacyDefaultsIsolation.withCleanIABDefaults(body)
    }
}
