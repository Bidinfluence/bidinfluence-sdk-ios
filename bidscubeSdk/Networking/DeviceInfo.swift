import Foundation
import UIKit

public struct DeviceInfo {
    
    public static var bundleId: String {
        Bundle.main.bundleIdentifier ?? "com.unknown.app"
    }
    
    public static var appName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Unknown App"
    }
    
    public static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
    
   public static var appStoreURL: String {
    if let appStoreURL = Bundle.main.object(forInfoDictionaryKey: "AppStoreURL") as? String {
        return appStoreURL
    }
    
    return "https://apps.apple.com"
}
    
    public static var deviceWidth: Int {
        Int(screenSizeInPoints.width * screenScale)
    }

    public static var deviceHeight: Int {
        Int(screenSizeInPoints.height * screenScale)
    }

    /// Width in points for layout (prefers foreground window scene over legacy `UIScreen.main`).
    public static func screenWidthInPoints(fallbackView: UIView? = nil) -> CGFloat {
        if let view = fallbackView, view.bounds.width > 0 {
            return view.bounds.width
        }
        return screenSizeInPoints.width
    }

    public static func screenHeightInPoints(fallbackView: UIView? = nil) -> CGFloat {
        if let view = fallbackView, view.bounds.height > 0 {
            return view.bounds.height
        }
        return screenSizeInPoints.height
    }

    private static var screenSizeInPoints: CGSize {
        if let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }),
           let window = scene.windows.first(where: { $0.isKeyWindow }) ?? scene.windows.first {
            return window.bounds.size
        }
        return UIScreen.main.bounds.size
    }

    private static var screenScale: CGFloat {
        if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first {
            return scene.screen.scale
        }
        return UIScreen.main.scale
    }
    
    public static var language: String {
        Locale.preferredLanguages.first ?? "en"
    }
    
    public static var userAgent: String {
        let osVersionToken = UIDevice.current.systemVersion.replacingOccurrences(of: ".", with: "_")
        let safariVersionToken = systemMajorMinorVersion
        let cpuToken = UIDevice.current.userInterfaceIdiom == .pad ? "iPad; CPU OS" : "iPhone; CPU iPhone OS"

        return "Mozilla/5.0 (\(cpuToken) \(osVersionToken) like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/\(safariVersionToken) Mobile/15E148 Safari/604.1"
    }

    private static var systemMajorMinorVersion: String {
        let versionParts = UIDevice.current.systemVersion.split(separator: ".")
        if versionParts.count >= 2 {
            return "\(versionParts[0]).\(versionParts[1])"
        }
        return UIDevice.current.systemVersion
    }
    
    public static var isTrackingEnabled: Bool {
        ConsentManager.resolve().shouldSendIDFA
    }

    /// IDFA when allowed; empty when gated. Never a stand-in zero UUID.
    public static var advertisingIdentifier: String {
        ConsentManager.resolve().ifa ?? ""
    }
    
    public static var doNotTrack: Int {
        ConsentManager.resolve().dnt == "1" ? 1 : 0
    }
    
    public static var gdpr: String {
        ConsentManager.resolve().gdpr ?? ""
    }
    
    public static var gdprConsent: String {
        ConsentManager.resolve().gdprConsent ?? ""
    }
    
    public static var usPrivacy: String {
        ConsentManager.resolve().usPrivacy ?? ""
    }
    
    public static var ccpa: String {
        ConsentManager.resolve().ccpa ?? ""
    }
    
    public static var coppa: String {
        ConsentManager.resolve().coppa
    }
    
    public static var debugInfo:[String: Any] {
        return [
            "bundleId": bundleId,
            "appName": appName,
            "appVersion": appVersion,
            "deviceWidth": deviceWidth,
            "deviceHeight": deviceHeight,
            "language": language,
            "userAgent": userAgent,
            "trackingEnabled": isTrackingEnabled,
            "advertisingId": advertisingIdentifier,
            "doNotTrack": doNotTrack,
            "systemVersion": UIDevice.current.systemVersion,
            "deviceModel": UIDevice.current.model
        ]
    }
}
