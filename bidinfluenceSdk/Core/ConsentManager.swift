import Foundation
import AdSupport
import AppTrackingTransparency

/// Resolved privacy signals for a single ad request.
///
/// Built on every request from `UserDefaults.standard` IAB keys plus optional
/// `SDKConfig` overrides. Explicit config values take precedence.
public struct PrivacySignals: Equatable {
    /// `"1"` / `"0"` when GDPR applicability is known; `nil` to omit the param.
    public let gdpr: String?
    /// IAB TCF v2.2 consent string (`gdpr_consent`); `nil` when unavailable.
    public let gdprConsent: String?
    /// IAB US Privacy string (`us_privacy`); `nil` when unavailable.
    public let usPrivacy: String?
    /// Optional CCPA flag if a real stored value exists.
    public let ccpa: String?
    /// `"1"` or `"0"` (`coppa`).
    public let coppa: String
    /// IDFA to send as `ifa`. `nil` when gated or zeroed — never the zero UUID.
    public let ifa: String?
    /// `"1"` or `"0"` (`dnt`).
    public let dnt: String
    /// Whether IDFA is allowed after ATT / COPPA / GDPR / US Privacy checks.
    public let shouldSendIDFA: Bool
}

/// Reads IAB TCF v2.2 and US Privacy strings from `UserDefaults.standard`
/// (the suite Google UMP and AppLovin MAX write to) on every ad request.
///
/// Do **not** use `UserDefaults(suiteName:)` here — CMPs write to `.standard`.
public enum ConsentManager {

    public static let zeroedIDFA = "00000000-0000-0000-0000-000000000000"

    public static let iabTCFConsentStringKey = "IABTCF_TCString"
    public static let iabTCFGdprAppliesKey = "IABTCF_gdprApplies"
    public static let iabUSPrivacyStringKey = "IABUSPrivacy_String"
    public static let iabCCPAConsentKey = "IABCCPA_Consent"

    /// Injected in unit tests. Production always uses ATT / LAT.
    internal static var trackingAuthorizedProvider: () -> Bool = defaultTrackingAuthorized

    /// Injected in unit tests. Production reads `ASIdentifierManager`.
    internal static var advertisingIdentifierProvider: () -> String? = defaultAdvertisingIdentifier

    internal static func resetTestHooks() {
        trackingAuthorizedProvider = defaultTrackingAuthorized
        advertisingIdentifierProvider = defaultAdvertisingIdentifier
    }

    /// Resolve privacy signals for the current request.
    ///
    /// - Parameter config: Explicit SDK overrides. When `nil`, uses the
    ///   initialized `BidinfluenceSDK` configuration if present.
    /// - Returns: Fresh values read from `UserDefaults.standard` plus overrides.
    public static func resolve(config: SDKConfig? = nil) -> PrivacySignals {
        let config = config ?? BidinfluenceSDK.getConfiguration()
        let defaults = UserDefaults.standard

        let storedTCString = trimmed(defaults.string(forKey: iabTCFConsentStringKey))
        let storedUSPrivacy = trimmed(defaults.string(forKey: iabUSPrivacyStringKey))
        let storedCCPA = trimmed(defaults.string(forKey: iabCCPAConsentKey))
        let storedGdprApplies = parseGdprApplies(defaults.object(forKey: iabTCFGdprAppliesKey))

        let gdprConsent = firstNonEmpty(config?.gdprConsent, storedTCString)
        let usPrivacy = firstNonEmpty(config?.usPrivacy, storedUSPrivacy)
        let ccpa = storedCCPA
        let coppaEnabled = config?.coppa ?? false

        let gdprApplies = resolveGdprApplies(
            explicitGdpr: config?.gdpr,
            hasUserConsent: config?.hasUserConsent,
            gdprConsent: gdprConsent,
            storedApplies: storedGdprApplies
        )

        let doNotSell = config?.doNotSell ?? usPrivacyIndicatesDoNotSell(usPrivacy)

        let gdprBlocksIDFA = (gdprApplies == true) && (
            config?.hasUserConsent == false || gdprConsent == nil
        )

        let trackingAuthorized = trackingAuthorizedProvider()
        let shouldSendIDFA = trackingAuthorized
            && !coppaEnabled
            && !gdprBlocksIDFA
            && !doNotSell

        let ifa: String?
        if shouldSendIDFA, let raw = advertisingIdentifierProvider() {
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if value.isEmpty || value == zeroedIDFA {
                ifa = nil
            } else {
                ifa = value
            }
        } else {
            ifa = nil
        }

        return PrivacySignals(
            gdpr: gdprApplies.map { $0 ? "1" : "0" },
            gdprConsent: gdprConsent,
            usPrivacy: usPrivacy,
            ccpa: ccpa,
            coppa: coppaEnabled ? "1" : "0",
            ifa: ifa,
            dnt: shouldSendIDFA ? "0" : "1",
            shouldSendIDFA: shouldSendIDFA
        )
    }

    /// `IABUSPrivacy_String` 3rd character `Y` means the user opted out of sale.
    public static func usPrivacyIndicatesDoNotSell(_ usPrivacy: String?) -> Bool {
        guard let usPrivacy, usPrivacy.count >= 3 else { return false }
        let index = usPrivacy.index(usPrivacy.startIndex, offsetBy: 2)
        return usPrivacy[index].uppercased() == "Y"
    }

    /// Parses `IABTCF_gdprApplies` from `UserDefaults.standard.object(forKey:)`.
    /// Accepts `Int`, `NSNumber`, `Bool`, and `"0"`/`"1"`/`"true"`/`"false"` strings.
    public static func parseGdprApplies(_ value: Any?) -> Bool? {
        guard let value else { return nil }

        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                return number.boolValue
            }
            return number.intValue != 0
        }
        if let bool = value as? Bool {
            return bool
        }
        if let int = value as? Int {
            return int != 0
        }
        if let string = value as? String {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if trimmed == "1" || trimmed == "true" { return true }
            if trimmed == "0" || trimmed == "false" { return false }
        }
        return nil
    }

    // MARK: - Private

    private static func resolveGdprApplies(
        explicitGdpr: Bool?,
        hasUserConsent: Bool?,
        gdprConsent: String?,
        storedApplies: Bool?
    ) -> Bool? {
        if let explicitGdpr {
            return explicitGdpr
        }
        // Explicit denial without a TCF string still means GDPR applies.
        if hasUserConsent == false && gdprConsent == nil {
            return true
        }
        if let storedApplies {
            return storedApplies
        }
        if gdprConsent != nil {
            return true
        }
        return nil
    }

    private static func firstNonEmpty(_ explicit: String?, _ fallback: String?) -> String? {
        if let explicit, let trimmed = trimmed(explicit) {
            return trimmed
        }
        return fallback
    }

    private static func trimmed(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func defaultTrackingAuthorized() -> Bool {
        if #available(iOS 14, *) {
            return ATTrackingManager.trackingAuthorizationStatus == .authorized
        }
        return ASIdentifierManager.shared().isAdvertisingTrackingEnabled
    }

    private static func defaultAdvertisingIdentifier() -> String? {
        let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        if idfa == zeroedIDFA { return nil }
        return idfa
    }
}
