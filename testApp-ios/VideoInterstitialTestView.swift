import SwiftUI
import bidinfluenceSdk

struct VideoInterstitialTestView: View {
    private let delegate = TestAdDelegate()
    @State private var selectedSample = QaBidrTestVideos.samples[0]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Video Interstitial Tests")
                    .font(.headline)
                    .padding(.top)

                Group {
                    Text("Publisher CTV — interstitial / rewarded")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Picker("Sample", selection: $selectedSample) {
                        ForEach(QaBidrTestVideos.samples) { sample in
                            Text(sample.label).tag(sample)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    qaButton(
                        title: "Interstitial · \(selectedSample.label)",
                        subtitle: "Skip after 15s · VideoInterstitial player",
                        color: .red
                    ) {
                        presentInterstitial(vast: QaBidrTestVideos.interstitialVast(selectedSample))
                    }

                    qaButton(
                        title: "Rewarded · \(selectedSample.label)",
                        subtitle: "No skip · reward after COMPLETE",
                        color: .purple
                    ) {
                        presentRewarded(vast: QaBidrTestVideos.rewardedVast(selectedSample))
                    }
                }

                Group {
                    Text("QA — Preview Fallback")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    qaButton(
                        title: "Case 1: VAST without preview",
                        subtitle: "No skip · closes after video",
                        color: .orange
                    ) {
                        present(vast: BidinfluenceSDKVideoInterstitialQA.vastWithoutPreview)
                    }

                    qaButton(
                        title: "Case 2: VAST with preview",
                        subtitle: "Skip after 5s · end card with companion image",
                        color: .green
                    ) {
                        present(vast: BidinfluenceSDKVideoInterstitialQA.vastWithPreview)
                    }
                }

                Group {
                    Text("QA — Preview screen only (end card)")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    qaButton(
                        title: "Preview: default fallback image",
                        subtitle: "No VAST companion · SDK default preview",
                        color: .purple
                    ) {
                        presentEndCardPreview(vast: BidinfluenceSDKVideoInterstitialQA.vastWithoutPreview)
                    }

                    qaButton(
                        title: "Preview: parsed companion image",
                        subtitle: "From VAST StaticResource · google.com",
                        color: .blue
                    ) {
                        presentEndCardPreview(vast: BidinfluenceSDKVideoInterstitialQA.vastWithPreview)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Video Interstitial")
    }

    private func qaButton(
        title: String,
        subtitle: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .opacity(0.9)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(color)
            .cornerRadius(10)
        }
    }

    private func presenter() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
            .flatMap(topViewController)
    }

    private func topViewController(from root: UIViewController) -> UIViewController {
        if let presented = root.presentedViewController {
            return topViewController(from: presented)
        }
        if let nav = root as? UINavigationController, let visible = nav.visibleViewController {
            return topViewController(from: visible)
        }
        return root
    }

    private func present(vast: String) {
        presentInterstitial(vast: vast)
    }

    private func presentInterstitial(vast: String) {
        guard let host = presenter() else { return }
        BidinfluenceSDK.presentTestVideoInterstitial(from: host, vastXML: vast, callback: delegate)
    }

    private func presentRewarded(vast: String) {
        guard let host = presenter() else { return }
        let rewarded = TestRewardedHostViewController(
            placementId: "qa-rewarded-\(selectedSample.id)",
            vastXML: vast,
            callback: delegate
        )
        host.present(rewarded, animated: true)
    }

    private func presentEndCardPreview(vast: String) {
        guard let host = presenter() else { return }
        BidinfluenceSDK.presentTestEndCardPreview(from: host, vastXML: vast, callback: delegate)
    }
}
