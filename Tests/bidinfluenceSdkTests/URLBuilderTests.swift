import Foundation
import Testing
@testable import bidinfluenceSdk

struct URLBuilderTests {

    @Test func customBaseAndPlacement() {
        let url = URLBuilder.buildAdRequestURL(
            base: "https://example.test/sdk",
            placementId: "20212",
            adType: .image,
            position: .unknown,
            timeoutMs: 1000,
            debug: false,
            includeSKAdNetworks: false
        )
        #expect(url?.host == "example.test")
        #expect(url?.path == "/sdk")
        let items = queryItems(url)
        #expect(items["placementId"] == "20212")
        #expect(items["c"] == Constants.AdTypes.image)
        #expect(items["user_id"] == nil)
    }

    @Test func includesUserId() {
        let url = URLBuilder.buildAdRequestURL(
            base: "https://example.test/sdk",
            placementId: "20214",
            adType: .native,
            position: .unknown,
            timeoutMs: 1000,
            debug: false,
            includeSKAdNetworks: false,
            userId: "user-99"
        )
        let items = queryItems(url)
        #expect(items["user_id"] == "user-99")
        #expect(items["c"] == Constants.AdTypes.native)
    }

    @Test func omitsBlankUserId() {
        let url = URLBuilder.buildAdRequestURL(
            base: "https://example.test/sdk",
            placementId: "p1",
            adType: .native,
            position: .unknown,
            timeoutMs: 1000,
            debug: false,
            includeSKAdNetworks: false,
            userId: "   "
        )
        #expect(queryItems(url)["user_id"] == nil)
    }

    @Test func serializesPrivacyParamsAndOmitsGatedIDFA() {
        PrivacyDefaultsIsolation.withCleanIABDefaults {
            ConsentManager.trackingAuthorizedProvider = { true }
            ConsentManager.advertisingIdentifierProvider = { "E621E1F8-C36C-495A-93FC-0C247A3E6E5F" }

            let config = SDKConfig.Builder()
                .gdpr(true)
                .hasUserConsent(false)
                .gdprConsent("CPfromconfig")
                .usPrivacy("1YNN")
                .coppa(true)
                .build()

            let url = URLBuilder.buildAdRequestURL(
                base: "https://example.test/sdk",
                placementId: "p-privacy",
                adType: .image,
                position: .unknown,
                timeoutMs: 1000,
                debug: false,
                includeSKAdNetworks: false,
                config: config
            )
            let items = queryItems(url)
            #expect(items["gdpr"] == "1")
            #expect(items["gdpr_consent"] == "CPfromconfig")
            #expect(items["us_privacy"] == "1YNN")
            #expect(items["coppa"] == "1")
            #expect(items["ifa"] == nil)
            #expect(items["dnt"] == "1")
        }
    }

    @Test func includesIDFAWhenTrackingAllowed() {
        PrivacyDefaultsIsolation.withCleanIABDefaults {
            UserDefaults.standard.set(0, forKey: ConsentManager.iabTCFGdprAppliesKey)
            ConsentManager.trackingAuthorizedProvider = { true }
            ConsentManager.advertisingIdentifierProvider = { "E621E1F8-C36C-495A-93FC-0C247A3E6E5F" }

            let url = URLBuilder.buildAdRequestURL(
                base: "https://example.test/sdk",
                placementId: "p-ifa",
                adType: .native,
                position: .unknown,
                timeoutMs: 1000,
                debug: false,
                includeSKAdNetworks: false,
                config: SDKConfig.Builder().build()
            )
            let items = queryItems(url)
            #expect(items["ifa"] == "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")
            #expect(items["coppa"] == "0")
            #expect(items["gdpr"] == "0")
            #expect(items["dnt"] == "0")
        }
    }

    private func queryItems(_ url: URL?) -> [String: String] {
        guard let url,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let items = components.queryItems else {
            return [:]
        }
        var map: [String: String] = [:]
        for item in items {
            map[item.name] = item.value
        }
        return map
    }
}

struct NetworkErrorTests {

    @Test func mapsURLErrorCodes() {
        let timeout = NetworkError.from(error: URLError(.timedOut))
        #expect(timeout.errorCode == Constants.ErrorCodes.timeoutError)

        let offline = NetworkError.from(error: URLError(.notConnectedToInternet))
        #expect(offline.errorCode == Constants.ErrorCodes.networkError)

        let unknown = NetworkError.from(error: URLError(.badURL))
        #expect(unknown.errorCode == Constants.ErrorCodes.networkError)
    }
}
