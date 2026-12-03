import SwiftUI

/// La navigation globale reste accessible depuis chaque écran des deux zones.
struct RedesignShellView<Events: View, Activity: View>: View {
    @Bindable var router: AppRouter
    let eventsAtRoot: Bool
    let activityBadge: Int
    let userId: String
    let userName: String?
    let onCreate: () -> Void
    @ViewBuilder let events: () -> Events
    @ViewBuilder let activity: () -> Activity

    static func showsHeader(zone: AppZone, eventsAtRoot: Bool) -> Bool {
        zone == .events && eventsAtRoot
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            tabs.tabBarMinimizeBehavior(.never)
        } else {
            tabs
        }
    }

    private var tabs: some View {
        TabView(selection: $router.zone) {
            Tab(AppZone.events.title, systemImage: AppZone.events.systemImage, value: AppZone.events) {
                events()
                    .safeAreaInset(edge: .top, spacing: 0) {
                        if Self.showsHeader(zone: router.zone, eventsAtRoot: eventsAtRoot) {
                            header
                        }
                    }
            }
            .accessibilityIdentifier("wk.nav.events")

            Tab(AppZone.activity.title, systemImage: AppZone.activity.systemImage, value: AppZone.activity) {
                activity()
            }
            .badge(activityBadge)
            .accessibilityIdentifier("wk.nav.activity")
        }
    }

    private var header: some View {
        HStack {
            Button {
                router.apply(.presentProfile)
            } label: {
                // Le libellé du bouton (« Profil ») remplace celui de la pile d'avatars.
                WKAvatarStack(avatars: [WKAvatar(id: userId, name: userName ?? "")])
                    .accessibilityHidden(true)
                    .frame(minWidth: WK.Size.minTapTarget, minHeight: WK.Size.minTapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "wk.nav.profile"))
            .wkAccessibilityID("wk.nav.profile")

            Spacer()

            Text(String(localized: "wk.wordmark"))
                .font(WK.Typo.headline)
                .foregroundStyle(WK.Colors.textTertiary)
                .accessibilityHidden(true)

            Spacer()

            WKCircleButton(
                systemImage: "plus",
                accessibilityLabel: String(localized: "wk.nav.create"),
                accessibilityID: "wk.nav.create",
                action: onCreate
            )

            WKCircleButton(
                systemImage: "gearshape",
                accessibilityLabel: String(localized: "wk.nav.settings"),
                accessibilityID: "wk.nav.settings"
            ) {
                router.apply(.presentSettings)
            }
        }
        .padding(.horizontal, WK.Space.screen)
        .padding(.vertical, WK.Space.xxs)
        // Le contenu défile sous l'en-tête (safeAreaInset) : un fond opaque évite la superposition.
        .background(WK.Colors.canvas.ignoresSafeArea(edges: .top))
    }
}
