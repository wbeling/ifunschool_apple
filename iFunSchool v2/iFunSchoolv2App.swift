import SwiftUI

@main
struct iFunSchoolv2App: App {
    private let isTestingOrSnapshot: Bool
    @State private var isLoading: Bool
    #if os(visionOS)
    @StateObject private var spatialCoordinator = SpatialGameCoordinator()
    #endif

    init() {
        let args = ProcessInfo.processInfo.arguments
        let testing = args.contains("-FASTLANE_SNAPSHOT") || args.contains("-ui_testing")
        self.isTestingOrSnapshot = testing
        _isLoading = State(initialValue: !testing)

        // Trigger Game Center authentication immediately on app launch
        print("[AppLaunch][tvOS/All] App initializing. Triggering AchievementService.shared.authenticateLocalPlayer()...")
        AchievementService.shared.authenticateLocalPlayer()
    }

    var body: some Scene {
        #if os(visionOS)
        WindowGroup("iFunSchool", id: SpatialGameCoordinator.mainWindowID) {
            ZStack {
                ContentView()
                    .environmentObject(spatialCoordinator)
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    LoadingView()
                        .transition(.opacity.animation(.easeInOut(duration: 0.4)))
                }
            }
            .preferredColorScheme(isTestingOrSnapshot ? .light : nil)
            .onAppear {
                if !isTestingOrSnapshot {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            isLoading = false
                        }
                    }
                }
            }
        }
        .defaultSize(width: 1020, height: 760)
        #else
        WindowGroup("iFunSchool") {
            ZStack {
                ContentView()
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    LoadingView()
                        .transition(.opacity.animation(.easeInOut(duration: 0.4)))
                }
            }
            .preferredColorScheme(isTestingOrSnapshot ? .light : nil)
            .onAppear {
                if !isTestingOrSnapshot {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            isLoading = false
                        }
                    }
                }
            }
        }
        #endif

        #if os(visionOS)
        ImmersiveSpace(id: SpatialGameCoordinator.immersiveSpaceID) {
            SpatialGameImmersiveView()
                .environmentObject(spatialCoordinator)
        }
        .immersionStyle(selection: .constant(.mixed), in: .mixed)
        #endif
    }
}
