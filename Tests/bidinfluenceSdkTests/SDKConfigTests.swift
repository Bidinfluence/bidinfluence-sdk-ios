import Foundation
import Testing
@testable import bidinfluenceSdk

struct SDKConfigTests {

    @Test func builderDefaults() {
        let config = SDKConfig.Builder().build()
        #expect(config.autoClose == false)
        #expect(config.defaultAdTimeoutMs == 30_000)
        #expect(config.userId == nil)
        #expect(config.enableLogging == false)
        #expect(config.gdpr == nil)
        #expect(config.hasUserConsent == nil)
        #expect(config.gdprConsent == nil)
        #expect(config.usPrivacy == nil)
        #expect(config.doNotSell == nil)
        #expect(config.coppa == nil)
        #expect(config.isAgeRestrictedUser == nil)
        #expect(config.baseURL == Constants.baseURL)
    }

    @Test func userIdTrimsAndRejectsEmpty() {
        #expect(SDKConfig.Builder().userId("  abc  ").build().userId == "abc")
        #expect(SDKConfig.Builder().userId("   ").build().userId == nil)
        #expect(SDKConfig.Builder().userId(nil).build().userId == nil)
    }

    @Test func consentBuilderAndMutableOverrides() {
        let config = SDKConfig.Builder()
            .gdpr(true)
            .hasUserConsent(true)
            .gdprConsent("  CPabc  ")
            .usPrivacy("1YNN")
            .doNotSell(false)
            .isAgeRestrictedUser(true)
            .enableLogging(true)
            .build()

        #expect(config.gdpr == true)
        #expect(config.hasUserConsent == true)
        #expect(config.gdprConsent == "CPabc")
        #expect(config.usPrivacy == "1YNN")
        #expect(config.doNotSell == false)
        #expect(config.coppa == true)
        #expect(config.isAgeRestrictedUser == true)
        #expect(config.enableLogging == true)

        config.hasUserConsent = false
        config.coppa = false
        config.gdprConsent = nil
        #expect(config.hasUserConsent == false)
        #expect(config.isAgeRestrictedUser == false)
        #expect(config.gdprConsent == nil)
    }
}
