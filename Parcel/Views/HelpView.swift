import SwiftUI

/// Version details and a few troubleshooting tips. Nothing secret is shown here, so it is safe to screenshot.
struct HelpView: View {
    @EnvironmentObject private var store: ServerStore

    private var info: [String: Any] { Bundle.main.infoDictionary ?? [:] }
    private var version: String { info["CFBundleShortVersionString"] as? String ?? "?" }
    private var build: String { info["CFBundleVersion"] as? String ?? "?" }
    private var commit: String { info["ParcelCommit"] as? String ?? "?" }

    var body: some View {
        List {
            Section("This app") {
                row("Version", version)
                row("Build number", build)
                row("Commit", commit)
            }

            Section {
                ForEach(ServerKind.allCases) { kind in
                    let servers = store.profiles(of: kind)
                    HStack {
                        Label(kind.title, systemImage: kind.systemImage)
                        Spacer()
                        Text(summary(kind, servers))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.trailing)
                    }
                }
            } header: {
                Text("Saved servers")
            } footer: {
                Text("The server marked active is the one that tab is using. Addresses and keys are not shown.")
            }

            Section("Troubleshooting") {
                tip("Build number",
                    "Each build on GitHub has a run number. If this build number is lower than the newest run, you installed an older IPA.")
                tip("Can't find the server switcher",
                    "It only shows on the TV or Movies tab once two or more servers of that type are saved, for example two Sonarrs.")
                tip("Old app icon",
                    "iOS caches icons. Restart the phone, or delete and reinstall the app.")
                tip("Authentication failed",
                    "Use the API Key from the server's settings (not the NZB Key), and check the address and port.")
            }
        }
        .navigationTitle("Help")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func summary(_ kind: ServerKind, _ servers: [ServerProfile]) -> String {
        if servers.isEmpty { return "None" }
        if servers.count == 1 { return servers[0].name }
        let active: ServerProfile? = {
            switch kind {
            case .sonarr, .radarr: return store.active(of: kind)
            case .sabnzbd, .nzbget: return store.activeDownloader
            case .indexer: return nil
            }
        }()
        let names = servers.map { $0.id == active?.id ? "\($0.name) (active)" : $0.name }
        return "\(servers.count): " + names.joined(separator: ", ")
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(.secondary).textSelection(.enabled)
        }
    }

    private func tip(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline.weight(.semibold))
            Text(text).font(.footnote).foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
