import SwiftUI
import StoreKit
import CoreImage
import CoreImage.CIFilterBuiltins

struct StoreView: View {
    @StateObject private var storeKitService = StoreKitService.shared
    @Environment(\.presentationMode) private var presentationMode
    @State private var selectedLegalDocument: LegalDocument? = nil

    var body: some View {
        ZStack {
            mainContent
                .disabled(selectedLegalDocument != nil)
                .accessibilityHidden(selectedLegalDocument != nil)

            if let doc = selectedLegalDocument {
                QRCodeModalPopup(titleKey: doc.titleKey, urlString: doc.urlString) {
                    selectedLegalDocument = nil
                }
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selectedLegalDocument != nil)
    }

    @ViewBuilder
    private var mainContent: some View {
        #if os(macOS) || os(tvOS)
        VStack(spacing: 0) {
            // macOS / tvOS Window Header Bar
            HStack {
                Text(LocalizedStringKey("nav_store"))
                    .font(.title2.bold())
                Spacer()
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text(LocalizedStringKey("nav_done"))
                        .font(.headline)
                        #if os(tvOS)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        #endif
                }
                .buttonStyle(FunActionButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            Divider()

            ScrollView {
                VStack(spacing: 24) {
                    // Hero Header Card
                    heroHeader

                    // Error Alert Banner
                    if let errorMsg = storeKitService.purchaseError {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(errorMsg)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }

                    // Subscription Section (Subscriber Manage Card OR Purchase Options)
                    subscriptionSection

                    // Restored / Legacy Purchases Card (Visible only when legacy items were restored)
                    if storeKitService.isGodlikeLegacyPurchased || storeKitService.isStarLimitLegacyPurchased {
                        RestoredLegacyPurchasesCard()
                            .frame(maxWidth: .infinity)
                    }

                    // Standalone Restore Purchases Button at Bottom
                    restoreButton

                }
                #if os(tvOS)
                .padding(.horizontal, 56)
                .padding(.vertical, 36)
                #else
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                #endif
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(FunColors.bgColor.ignoresSafeArea())
        #if os(macOS)
        .frame(minWidth: 640, idealWidth: 700, minHeight: 700, idealHeight: 780)
        #elseif os(tvOS)
        .frame(minWidth: 1100, idealWidth: 1300, maxWidth: 1500, minHeight: 800, idealHeight: 900, maxHeight: 1000)
        #endif
        .onAppear {
            Task {
                await storeKitService.fetchProducts()
            }
        }
        #else
        NavigationView {
            ScrollView {
                HStack {
                    Text(LocalizedStringKey("nav_store"))
                        .font(.title2.bold())
                    Spacer()
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text(LocalizedStringKey("nav_done"))
                            .font(.headline)
                    }
                    .buttonStyle(FunActionButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)

                Divider()
                
                VStack(spacing: 24) {
                    // Hero Header Card
                    heroHeader

                    // Error Alert Banner
                    if let errorMsg = storeKitService.purchaseError {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(errorMsg)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }

                    // Subscription Section (Subscriber Manage Card OR Purchase Options)
                    subscriptionSection

                    // Restored / Legacy Purchases Card (Visible only when legacy items were restored)
                    if storeKitService.isGodlikeLegacyPurchased || storeKitService.isStarLimitLegacyPurchased {
                        RestoredLegacyPurchasesCard()
                    }

                    // Standalone Restore Purchases Button at Bottom
                    restoreButton
                }
                .padding(.horizontal, 16)
            }
            .background(FunColors.bgColor.ignoresSafeArea())
            #if os(iOS) || os(visionOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .onAppear {
                Task {
                    await storeKitService.fetchProducts()
                }
            }
        }
        #endif
    }

    // MARK: - Hero Header
    private var heroHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [FunColors.chalkboardGreen, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "crown.fill")
                    .font(.system(size: 38))
                    .foregroundColor(.yellow)
            }

            Text(LocalizedStringKey("store_title"))
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            Text(LocalizedStringKey("store_subtitle"))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
        .padding(.top, 12)
    }

    // MARK: - Subscription Section (Active Card or Tiers List)
    @ViewBuilder
    private var subscriptionSection: some View {
        if storeKitService.isSubscriptionActive {
            // Active Subscriber Card + Manage Subscription Button (No purchase choices shown)
            VStack(spacing: 16) {
                HStack(spacing: 14) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 38))
                        .foregroundColor(.green)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(LocalizedStringKey("store_active_subscriber_title"))
                            .font(.title3.bold())
                            .foregroundColor(.green)

                        Text(LocalizedStringKey("store_active_subscriber_subtext"))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                }
                .padding(18)
                .background(Color.green.opacity(0.12))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.green.opacity(0.4), lineWidth: 1.5)
                )

                Button(action: {
                    manageSubscription()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "gearshape.fill")
                            .font(.headline)
                        Text(LocalizedStringKey("store_manage_subscription_button"))
                            .font(.headline.bold())
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(14)
                }
                .buttonStyle(FunActionButtonStyle())
            }
        } else {
            // Subscription Tiers List (Sorted Shortest to Longest)
            VStack(alignment: .leading, spacing: 14) {
                Text(LocalizedStringKey("store_choose_subscription"))
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)

                ForEach(storeKitService.subscriptionPlanItems) { item in
                    SubscriptionCardRow(item: item)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func manageSubscription() {
        #if os(iOS) || os(visionOS)
        if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            Task {
                do {
                    try await AppStore.showManageSubscriptions(in: scene)
                } catch {
                    if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                        await UIApplication.shared.open(url)
                    }
                }
            }
        } else if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            Task {
                await UIApplication.shared.open(url)
            }
        }
        #elseif os(macOS)
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            NSWorkspace.shared.open(url)
        }
        #elseif os(tvOS)
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            Task {
                await UIApplication.shared.open(url)
            }
        }
        #endif
    }

    // MARK: - Standalone Restore Button & Auto-Renew Disclosure
    private var restoreButton: some View {
        VStack(spacing: 8) {
            Button(action: {
                Task {
                    await storeKitService.restorePurchases()
                }
            }) {
                HStack(spacing: 6) {
                    if storeKitService.isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.clockwise.circle")
                    }
                    Text(LocalizedStringKey("store_restore_purchases"))
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundColor(.blue)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(FunColors.fillColor)
                .cornerRadius(16)
            }
            .buttonStyle(FunChipButtonStyle())
            .disabled(storeKitService.isLoading)

            // Auto-renewable subscription disclosure note
            Text(LocalizedStringKey("store_footer_notice"))
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            // Legal Links (Terms of Use & Privacy Policy)
            legalLinksSection
                .padding(.bottom, 24)
        }
    }

    // MARK: - Legal Links Section (Terms & Privacy)
    private var legalLinksSection: some View {
        #if os(tvOS)
        HStack(spacing: 24) {
            Button(action: {
                selectedLegalDocument = .termsOfUse
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "doc.text")
                    Text(LocalizedStringKey("store_terms_of_use"))
                }
                .font(.footnote.weight(.medium))
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(FunColors.fillColor)
                .cornerRadius(14)
            }
            .buttonStyle(FunChipButtonStyle())

            Button(action: {
                selectedLegalDocument = .privacyPolicy
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "hand.raised")
                    Text(LocalizedStringKey("store_privacy_policy"))
                }
                .font(.footnote.weight(.medium))
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(FunColors.fillColor)
                .cornerRadius(14)
            }
            .buttonStyle(FunChipButtonStyle())
        }
        .padding(.top, 4)
        #else
        HStack(spacing: 12) {
            Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                Text(LocalizedStringKey("store_terms_of_use"))
                    .font(.caption2)
                    .foregroundColor(.blue)
            }

            Text("•")
                .font(.caption2)
                .foregroundColor(.secondary)

            Link(destination: URL(string: "https://ifunschool.beling.pl/en/privacy")!) {
                Text(LocalizedStringKey("store_privacy_policy"))
                    .font(.caption2)
                    .foregroundColor(.blue)
            }
        }
        .padding(.top, 4)
        #endif
    }
}

// MARK: - Introductory Offer Badge Subview
struct IntroOfferBadge: View {
    let details: IntroOfferDetails

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: details.isFreeTrial ? "gift.fill" : "sparkles")
                    .font(.subheadline)
                    .foregroundColor(details.isFreeTrial ? .green : .orange)

                VStack(alignment: .leading, spacing: 2) {
                    Text(details.fullNoticeText)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(details.isFreeTrial ? .green : .primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(LocalizedStringKey("store_intro_once_notice"))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(details.isFreeTrial ? Color.green.opacity(0.12) : Color.orange.opacity(0.12))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(details.isFreeTrial ? Color.green.opacity(0.3) : Color.orange.opacity(0.4), lineWidth: 1)
        )
    }
}

// MARK: - 12-Month Commitment Plan Badge Subview
struct CommitmentPlanBadge: View {
    let details: CommitmentPlanDetails

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "calendar.badge.clock")
                .font(.subheadline)
                .foregroundColor(.purple)

            VStack(alignment: .leading, spacing: 2) {
                Text(details.fullNoticeText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.purple.opacity(0.12))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.purple.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Subscription Card Component
struct SubscriptionCardRow: View {
    let item: SubscriptionPlanItem
    @StateObject private var storeKitService = StoreKitService.shared

    var product: Product { item.product }

    var body: some View {
        let isSubscribed = storeKitService.isSubscriptionActive
        let isCommitment = item.isCommitment
        let commitmentDetails = item.commitmentDetails
        let savingsPercent = isCommitment ? nil : storeKitService.savingsPercentage(for: product)
        let monthlyEquiv = isCommitment ? nil : storeKitService.monthlyEquivalentPriceString(for: product)
        let introDetails = isCommitment ? nil : storeKitService.introOfferDetails(for: product)

        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(product.displayName)
                        .font(.headline.bold())
                        .fixedSize(horizontal: false, vertical: true)

                    // Commitment Plan Badge vs Upfront & Savings Badges (rendered below title if present)
                    let hasUpfrontBadge = !isCommitment && storeKitService.hasCommitmentPlan(for: product)
                    if isCommitment || hasUpfrontBadge || savingsPercent != nil {
                        HStack(spacing: 6) {
                            if isCommitment {
                                Text(LocalizedStringKey("store_commitment_badge"))
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.purple)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            } else {
                                if hasUpfrontBadge {
                                    Text(LocalizedStringKey("store_plan_upfront_badge"))
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(FunColors.chalkboardGreen)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }

                                if let savings = savingsPercent {
                                    // Percentage Savings Badge (for longer tiers)
                                    Text(String(format: NSLocalizedString("store_save_percentage", comment: "Save %"), savings))
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(Color.orange)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }

                    if !product.description.isEmpty {
                        Text(product.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if let equiv = monthlyEquiv, storeKitService.periodInMonths(for: product) > 1.0 {
                        Text(String(format: NSLocalizedString("store_monthly_equivalent_format", comment: "Monthly equiv"), equiv))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    if let commitment = commitmentDetails {
                        Text(commitment.monthlyPriceString)
                            .font(.title3.bold())
                            .foregroundColor(FunColors.chalkboardGreen)

                        Text(commitment.totalCommitmentPriceString)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    } else {
                        Text(product.displayPrice)
                            .font(.title3.bold())
                            .foregroundColor(FunColors.chalkboardGreen)
                    }
                    
                    if let details = introDetails {
                        Text("\(details.introDurationString): \(details.introPriceString)")
                            .font(.caption2.bold())
                            .foregroundColor(.orange)
                    }
                }
            }

            // 12-Month Commitment Banner (shown only on commitment plan card)
            if let commitment = commitmentDetails {
                CommitmentPlanBadge(details: commitment)
            }

            // Introductory Offer Banner (shown only on upfront plan card)
            if let details = introDetails {
                IntroOfferBadge(details: details)
            }

            // Family Sharing Badge if enabled for this product
            if product.isFamilyShareable {
                HStack(spacing: 6) {
                    Image(systemName: "person.2.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                    Text(LocalizedStringKey("store_family_sharing_included"))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.blue)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            }

            // Subscribe Button
            Button(action: {
                Task {
                    _ = await storeKitService.purchase(product, withCommitment: isCommitment)
                }
            }) {
                HStack {
                    Spacer()
                    if storeKitService.isLoading {
                        ProgressView()
                            .scaleEffect(0.9)
                            .tint(.white)
                    } else {
                        let btnLabel: String = {
                            if let details = introDetails {
                                return details.subscribeButtonText
                            } else if let commitment = commitmentDetails {
                                return commitment.subscribeButtonText
                            } else {
                                return String(format: NSLocalizedString("store_subscribe_button", comment: "Subscribe"), product.displayPrice)
                            }
                        }()
                        Text(btnLabel)
                            .font(.headline.bold())
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .frame(minHeight: 48)
                .background(isSubscribed ? Color.gray : FunColors.chalkboardGreen)
                .cornerRadius(12)
            }
            .buttonStyle(FunBuyButtonStyle(cornerRadius: 12))
            .disabled(storeKitService.isLoading)
        }
        .padding(18)
        .background(FunColors.bgColor2)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    introDetails != nil ? Color.orange.opacity(0.8) :
                    (isCommitment ? Color.purple.opacity(0.7) :
                    (savingsPercent != nil ? Color.orange.opacity(0.6) : Color.clear)),
                    lineWidth: (introDetails != nil || isCommitment) ? 2 : 1.5
                )
        )
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Restored Legacy Purchases Card (Visible when items restored or available to buy)
struct RestoredLegacyPurchasesCard: View {
    @StateObject private var storeKitService = StoreKitService.shared

    private var godlikeTitle: String {
        storeKitService.godlikeProduct?.displayName ?? NSLocalizedString("store_legacy_godlike", comment: "")
    }

    private var godlikeDescription: String {
        if let desc = storeKitService.godlikeProduct?.description, !desc.isEmpty {
            return desc
        }
        return NSLocalizedString("store_desc_godlike", comment: "")
    }

    private var starLimitTitle: String {
        storeKitService.unlockProduct?.displayName ?? NSLocalizedString("store_legacy_limit", comment: "")
    }

    private var starLimitDescription: String {
        if let desc = storeKitService.unlockProduct?.description, !desc.isEmpty {
            return desc
        }
        return NSLocalizedString("store_desc_unlock_stars", comment: "")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizedStringKey("store_legacy_restored_header"))
                .font(.headline.bold())
                .foregroundColor(.green)

            Divider()

            // Godlike Difficulty Item
            if storeKitService.isGodlikeLegacyPurchased {
                HStack(alignment: .center) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(godlikeTitle)
                                .font(.subheadline.bold())
                            Text(godlikeDescription)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } icon: {
                        Image(systemName: "bolt.shield.fill")
                            .foregroundColor(FunColors.chalkboardGreen)
                    }

                    Spacer()

                    Text(LocalizedStringKey("store_status_restored"))
                        .font(.caption.bold())
                        .foregroundColor(.green)
                }
            }

            if storeKitService.isGodlikeLegacyPurchased && storeKitService.isStarLimitLegacyPurchased {
                Divider()
            }

            // Star Limit Boost Item
            if storeKitService.isStarLimitLegacyPurchased {
                HStack(alignment: .center) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(starLimitTitle)
                                .font(.subheadline.bold())
                            Text(starLimitDescription)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } icon: {
                        Image(systemName: "star.fill")
                            .foregroundColor(.orange)
                    }

                    Spacer()

                    Text(LocalizedStringKey("store_status_restored"))
                        .font(.caption.bold())
                        .foregroundColor(.green)
                }
            }
        }
        .padding(16)
        .background(Color.green.opacity(0.08))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.green.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Legal Documents Model
enum LegalDocument: Identifiable {
    case termsOfUse
    case privacyPolicy

    var id: String {
        switch self {
        case .termsOfUse: return "terms"
        case .privacyPolicy: return "privacy"
        }
    }

    var titleKey: LocalizedStringKey {
        switch self {
        case .termsOfUse: return "store_terms_of_use"
        case .privacyPolicy: return "store_privacy_policy"
        }
    }

    var urlString: String {
        switch self {
        case .termsOfUse: return "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
        case .privacyPolicy: return "https://ifunschool.beling.pl/en/privacy"
        }
    }
}

// MARK: - CoreImage QR Code Generator
struct QRCodeGenerator {
    static let shared = QRCodeGenerator()
    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()

    func generateQRCode(from string: String) -> CGImage? {
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"

        guard let outputImage = filter.outputImage else { return nil }
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledImage = outputImage.transformed(by: transform)
        return context.createCGImage(scaledImage, from: scaledImage.extent)
    }
}

// MARK: - QR Code Image View
struct QRCodeImageView: View {
    let urlString: String
    let size: CGFloat

    var body: some View {
        if let cgImage = QRCodeGenerator.shared.generateQRCode(from: urlString) {
            #if os(macOS)
            let img = NSImage(cgImage: cgImage, size: NSSize(width: size, height: size))
            Image(nsImage: img)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
            #else
            let img = UIImage(cgImage: cgImage)
            Image(uiImage: img)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
            #endif
        } else {
            Image(systemName: "qrcode")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - tvOS Legal Document / Web Link QR Code Modal Popup
struct QRCodeModalPopup: View {
    let titleKey: LocalizedStringKey
    let urlString: String
    let onDismiss: () -> Void

    @FocusState private var isDoneFocused: Bool
    @Namespace private var popupFocusScope

    var body: some View {
        ZStack {
            // Fullscreen backdrop
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }

            // Modal Card
            VStack(spacing: 24) {
                // Header (Title & instruction)
                VStack(spacing: 10) {
                    Text(titleKey)
                        .font(.title2.bold())
                        .foregroundColor(.primary)

                    Text(LocalizedStringKey("store_qr_scan_instruction"))
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }

                // QR Code with solid white background padding
                VStack(spacing: 12) {
                    QRCodeImageView(urlString: urlString, size: 240)
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(18)
                        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 5)

                    Text(urlString)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 16)
                }

                // Dismiss Button
                Button(action: onDismiss) {
                    Text(LocalizedStringKey("nav_done"))
                        .font(.headline.bold())
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                }
                .buttonStyle(FunActionButtonStyle())
                .focused($isDoneFocused)
            }
            .padding(36)
            .background(FunColors.bgColor2)
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.secondary.opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.4), radius: 25, x: 0, y: 10)
            .frame(maxWidth: 680)
            #if os(macOS) || os(tvOS)
            .focusScope(popupFocusScope)
            .defaultFocus($isDoneFocused, true)
            #endif
        }
        #if os(macOS) || os(tvOS)
        .onExitCommand {
            onDismiss()
        }
        #endif
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                isDoneFocused = true
            }
        }
    }
}

struct StoreView_Previews: PreviewProvider {
    static var previews: some View {
        StoreView()
    }
}
