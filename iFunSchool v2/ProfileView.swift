import SwiftUI
import GameKit

struct ProfileView<TopHeader: View>: View {
    @StateObject private var profileManager = ProfileManager.shared
    @ObservedObject private var gcPresenter = GameCenterPresenter.shared
    private let scoreStorage = ScoreStorage.shared

    let topHeader: TopHeader

    @State private var selectedLeaderboardID: String? = nil
    @State private var isShowingLeaderboard: Bool = false
    @State private var refreshTrigger: Bool = false

    init(@ViewBuilder topHeader: () -> TopHeader) {
        self.topHeader = topHeader()
    }

    private var currentGoldStars: Int {
        _ = refreshTrigger
        return scoreStorage.totalGoldStars
    }

    private var currentSilverStars: Int {
        _ = refreshTrigger
        return scoreStorage.totalSilverStars
    }

    private var currentTotalScore: Int {
        _ = refreshTrigger
        return Int(scoreStorage.totalScore)
    }

    private func currentScore(for level: GameLevel) -> Int {
        _ = refreshTrigger
        return Int(scoreStorage.totalScore(for: level))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                topHeader

                VStack(alignment: .leading, spacing: 20) {
                    Text(LocalizedStringKey("nav_profile"))
                        .font(.title2.bold())

                    // Active Profile Card
                    activeProfileCard

                    // Available Profiles Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text(LocalizedStringKey("profile_select_header"))
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 4)

                        ForEach(profileManager.availableProfiles) { profile in
                            profileOptionRow(profile: profile)
                        }
                    }

                    // Informational Footer Notice
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                        Text(LocalizedStringKey("profile_switch_notice"))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.blue.opacity(0.08))
                    .cornerRadius(10)
                }
                .padding(24)
            }
        }
        .background(FunColors.bgColor.ignoresSafeArea())
        .onAppear {
            refreshTrigger.toggle()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("iFunSchoolScoreUpdated"))) { _ in
            refreshTrigger.toggle()
        }
        #if !os(macOS) && !os(tvOS)
        .sheet(isPresented: $isShowingLeaderboard) {
            GameCenterView(state: .leaderboards, leaderboardID: selectedLeaderboardID)
        }
        #endif
        .alert(isPresented: $gcPresenter.showAuthenticationAlert) {
            Alert(
                title: Text(LocalizedStringKey("gamecenter_not_authenticated_title")),
                message: Text(LocalizedStringKey("gamecenter_not_authenticated_message")),
                dismissButton: .default(Text(LocalizedStringKey("dialog_ok")))
            )
        }
    }

    private var activeProfileCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(profileManager.activeProfile.isGameCenter ? Color.blue : Color.orange)
                        .frame(width: 56, height: 56)

                    Image(systemName: profileManager.activeProfile.isGameCenter ? "gamecontroller.fill" : "person.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizedStringKey("profile_active_label"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.secondary)

                    Text(profileManager.activeProfile.displayName)
                        .font(.title2.bold())
                        .foregroundColor(.primary)

                    HStack(spacing: 14) {
                        HStack(spacing: 5) {
                            Image(systemName: "star.circle.fill")
                                .font(.headline)
                                .foregroundColor(.yellow)
                            Text("\(currentGoldStars)")
                                .font(.headline)
                        }

                        HStack(spacing: 5) {
                            Image(systemName: "star.fill")
                                .font(.headline)
                                .foregroundColor(.gray)
                            Text("\(currentSilverStars)")
                                .font(.headline)
                        }
                    }
                }

                Spacer()
            }

            Divider()

            // Total Points Summary
            HStack(spacing: 10) {
                Image(systemName: "trophy.fill")
                    .font(.title3)
                    .foregroundColor(.blue)

                Text(LocalizedStringKey("footer_total_score"))
                    .font(.headline)
                    .foregroundColor(.secondary)

                Spacer()

                Text("\(currentTotalScore) pts")
                    .font(.title2.bold())
                    .foregroundColor(.blue)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.blue.opacity(0.08))
            .cornerRadius(10)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text(LocalizedStringKey("profile_scores_by_level"))
                    .font(.subheadline.bold())
                    .foregroundColor(.secondary)

                VStack(spacing: 10) {
                    ForEach(GameLevel.allCases) { level in
                        let pts = currentScore(for: level)
                        let leaderID = "pl.beling.ifunschool.totalLvl\(level.rawValue)"

                        HStack {
                            Text(level.title)
                                .font(.body.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(level == .godlike ? Color.black : level.badgeColor.opacity(0.15))
                                .foregroundColor(level == .godlike ? Color.white : level.badgeColor)
                                .cornerRadius(8)

                            Spacer()

                            Button(action: {
                                #if os(macOS) || os(tvOS)
                                GameCenterPresenter.shared.show(state: .leaderboards, leaderboardID: leaderID)
                                #else
                                if GKLocalPlayer.local.isAuthenticated {
                                    selectedLeaderboardID = leaderID
                                    isShowingLeaderboard = true
                                } else {
                                    gcPresenter.showAuthenticationAlert = true
                                }
                                #endif
                            }) {
                                HStack(spacing: 6) {
                                    Text("\(pts) pts")
                                        .font(.body.bold())
                                        .foregroundColor(.primary)

                                    Image(systemName: "list.number")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.08))
                                .cornerRadius(8)
                            }
                            .buttonStyle(FunActionButtonStyle())
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(16)
    }

    private func profileOptionRow(profile: PlayerProfile) -> some View {
        let isSelected = profile.id == profileManager.activeProfile.id

        return Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                profileManager.selectProfile(profile)
            }
        }) {
            HStack(spacing: 14) {
                Image(systemName: profile.isGameCenter ? "gamecontroller.fill" : "person.fill")
                    .font(.title2)
                    .foregroundColor(profile.isGameCenter ? .blue : .orange)
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(profile.isGameCenter ? LocalizedStringKey("profile_gc_signed_in") : LocalizedStringKey("profile_local_user"))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                }
            }
            .padding(14)
            .background(isSelected ? Color.green.opacity(0.1) : Color.secondary.opacity(0.06))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.green.opacity(0.4) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(FunActionButtonStyle(scaleOnFocus: false)) //  
    }
}

extension ProfileView where TopHeader == EmptyView {
    init() {
        self.init(topHeader: { EmptyView() })
    }
}
