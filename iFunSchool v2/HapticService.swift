#if(!os(macOS))
import UIKit
#endif

class HapticService {
    static let shared = HapticService()

    #if(os(iOS))
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let lightImpactGenerator = UIImpactFeedbackGenerator(style: .light)
    private let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpactGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let selectionGenerator = UISelectionFeedbackGenerator()
    #endif

    private init() {
        #if(os(iOS))
        notificationGenerator.prepare()
        lightImpactGenerator.prepare()
        impactGenerator.prepare()
        heavyImpactGenerator.prepare()
        selectionGenerator.prepare()
        #endif
    }

    func playSuccess() {
        #if(os(iOS))
        notificationGenerator.notificationOccurred(.success)
        #endif
    }

    func playError() {
        #if(os(iOS))
        notificationGenerator.notificationOccurred(.error)
        #endif
    }

    func playLightImpact() {
        #if(os(iOS))
        lightImpactGenerator.impactOccurred()
        lightImpactGenerator.prepare()
        #endif
    }

    func playImpact() {
        #if(os(iOS))
        impactGenerator.impactOccurred()
        #endif
    }

    func playHeavyImpact() {
        #if(os(iOS))
        heavyImpactGenerator.impactOccurred(intensity: 1.0)
        heavyImpactGenerator.prepare()
        #endif
    }

    func playSelection() {
        #if(os(iOS))
        selectionGenerator.selectionChanged()
        #endif
    }
}
