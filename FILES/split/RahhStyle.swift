import Foundation
import SwiftUI

struct ChessEngineAsset: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let detail: String
    let filename: String
    let url: String
}

extension ChessEngineAsset {
    var configuredURL: String {
        let env = ProcessInfo.processInfo.environment
        switch id {
        case "maia2-rapid": return env["MAIA2_URL"] ?? url
        case "maia3-79m": return env["MAIA_URL"] ?? url
        case "maia3-23m": return env["MAIA_SMALL_URL"] ?? url
        case "maia1-1500": return env["MAIA_URL"] ?? url
        default: return url
        }
    }
}

enum ChessEngineCatalog {
    static let assets: [ChessEngineAsset] = [
        ChessEngineAsset(
            id: "stockfish",
            name: "Local Stockfish 16",
            detail: "Stockfish 16 is compiled into the app with its NNUE network. No download, no account, no network access needed.",
            filename: "stockfish",
            url: ""
        ),
        ChessEngineAsset(
            id: "maia2-rapid",
            name: "Maia-2 Rapid (built in)",
            detail: "Official Maia-2 rapid converted to CoreML and bundled offline. The optional download keeps the original PyTorch checkpoint for provenance; play always uses the bundled model unless an online endpoint is set.",
            filename: "maia2-rapid.pt",
            url: "https://drive.google.com/uc?id=1gbC1-c7c0EQOPPAVpGWubezeEW8grVwc"
        ),
        ChessEngineAsset(
            id: "maia3-79m",
            name: "Maia-3 79M",
            detail: "Newest human-like Maia checkpoint. Paste a direct model URL; the app downloads it to Documents/Engines.",
            filename: "maia3-79m.nnue",
            url: ""
        ),
        ChessEngineAsset(
            id: "maia3-23m",
            name: "Maia-3 23M",
            detail: "Smaller Maia-3 checkpoint for phones with less storage.",
            filename: "maia3-23m.nnue",
            url: ""
        ),
        ChessEngineAsset(
            id: "maia1-1500",
            name: "Maia-1 1500",
            detail: "Classic skill-band model, roughly 1500 ELO sparring.",
            filename: "maia1-1500.nnue",
            url: ""
        )
    ]
}

final class ChessEngineDownloadManager: NSObject, ObservableObject, URLSessionDownloadDelegate {
    @Published var progress: [String: Double] = [:]
    @Published var message: [String: String] = [:]

    private var taskIDs: [Int: String] = [:]

    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.background(withIdentifier: "com.neguyspec.chess.engine.downloads")
        config.isDiscretionary = false
        config.sessionSendsLaunchEvents = true
        return URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }()

    private var engineDirectory: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let directory = documents.appendingPathComponent("Engines", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    func isInstalled(_ asset: ChessEngineAsset) -> Bool {
        if asset.id == "stockfish" { return true }
        if asset.id == "maia2-rapid" { return LocalMaia.isBundled }
        return FileManager.default.fileExists(atPath: engineDirectory.appendingPathComponent(asset.filename).path)
    }

    func installedPath(_ asset: ChessEngineAsset) -> String {
        if asset.id == "stockfish" { return "Built into app · \(LocalStockfish.version)" }
        if asset.id == "maia2-rapid" { return LocalMaia.statusText }
        return engineDirectory.appendingPathComponent(asset.filename).path
    }

    func download(_ asset: ChessEngineAsset, urlString: String) {
        guard let url = URL(string: urlString),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            message[asset.id] = "Paste a direct http(s) URL first."
            return
        }
        message[asset.id] = "Downloading…"
        progress[asset.id] = 0
        let task = session.downloadTask(with: url)
        taskIDs[task.taskIdentifier] = asset.id
        task.resume()
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didWriteData bytesWritten: Int64, totalBytesWritten: Int64,
                    totalBytesExpectedToWrite: Int64) {
        guard let id = taskIDs[downloadTask.taskIdentifier], totalBytesExpectedToWrite > 0 else { return }
        let value = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
        DispatchQueue.main.async { self.progress[id] = value }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        guard let id = taskIDs[downloadTask.taskIdentifier],
              let asset = ChessEngineCatalog.assets.first(where: { $0.id == id }) else { return }
        let destination = engineDirectory.appendingPathComponent(asset.filename)
        try? FileManager.default.removeItem(at: destination)
        do {
            try FileManager.default.moveItem(at: location, to: destination)
            DispatchQueue.main.async {
                self.progress[id] = 1
                self.message[id] = "Installed in Documents/Engines"
            }
        } catch {
            DispatchQueue.main.async { self.message[id] = "Save failed: \(error.localizedDescription)" }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let id = taskIDs[task.taskIdentifier], let error else { return }
        DispatchQueue.main.async { self.message[id] = "Download failed: \(error.localizedDescription)" }
    }
}

struct ChessEngineLibraryView: View {
    @EnvironmentObject private var manager: ChessEngineDownloadManager
    @AppStorage("workshopMaiaOnlineURL") private var maiaOnlineURL = ""
    @AppStorage("workshopMaiaOnlineToken") private var maiaOnlineToken = ""

    @State private var urls: [String: String] = Dictionary(
        uniqueKeysWithValues: ChessEngineCatalog.assets.map { ($0.id, $0.configuredURL) }
    )

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Engine files", systemImage: "externaldrive.connected.to.line.below")
                .font(.headline)
                .foregroundColor(RahhStyle.accent)

            Text("Local Stockfish and Maia-2 rapid are bundled for offline play. Other Maia checkpoints stay opt-in: paste a direct download URL and the app saves it in Documents/Engines.")
                .font(.caption)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Label("Online Maia play", systemImage: "wifi")
                    .font(.caption.weight(.bold))
                    .foregroundColor(RahhStyle.accent)
                Text("Optional HTTPS endpoint: POST {\"fen\":\"...\",\"selfElo\":1200,\"oppoElo\":1200} and return {\"move\":\"e2e4\"} or plain e2e4. Human-style bots use it when set and fall back to bundled Maia-2 if it fails.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                TextField("https://your-maia-service/move", text: $maiaOnlineURL)
                    .textFieldStyle(.roundedBorder)
                    .font(.caption2)
                    .disableAutocorrection(true)
                    .textInputAutocapitalization(.never)
                SecureField("Bearer token (optional)", text: $maiaOnlineToken)
                    .textFieldStyle(.roundedBorder)
                    .font(.caption2)
                HStack(spacing: 10) {
                    Link("Maia 1100 on Lichess", destination: URL(string: "https://lichess.org/@/Maia-1100")!)
                    Link("Maia 1500", destination: URL(string: "https://lichess.org/@/Maia-1500")!)
                    Link("Maia 1900", destination: URL(string: "https://lichess.org/@/Maia-1900")!)
                }
                .font(.caption2)
                Text(LocalMaia.hasOnlineEndpoint ? "Online move endpoint configured." : "No online endpoint configured; offline Maia-2 is active.")
                    .font(.caption2)
                    .foregroundColor(LocalMaia.hasOnlineEndpoint ? .green : .secondary)
            }
            .padding(12)
            .rahhPanel()
            .cornerRadius(6)

            ForEach(ChessEngineCatalog.assets) { asset in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(asset.name)
                            .font(.subheadline.weight(.bold))
                        Spacer(minLength: 0)
                        if manager.isInstalled(asset) {
                            Label("Installed", systemImage: "checkmark.circle.fill")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.green)
                        }
                    }
                    Text(asset.detail)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    if asset.id == "stockfish" {
                        Label("Built in · \(LocalStockfish.version)", systemImage: "cpu")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    } else if asset.id == "maia2-rapid" {
                        Label(LocalMaia.statusText, systemImage: "brain.head.profile")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        TextField("Original checkpoint URL", text: binding(for: asset))
                            .textFieldStyle(.roundedBorder)
                            .font(.caption2)
                            .disableAutocorrection(true)
                            .textInputAutocapitalization(.never)
                        if (manager.progress[asset.id] ?? 0) > 0 {
                            ProgressView(value: manager.progress[asset.id] ?? 0)
                        }
                        Button(action: { manager.download(asset, urlString: urls[asset.id] ?? asset.configuredURL) }) {
                            Label("Download checkpoint", systemImage: "arrow.down.circle")
                                .font(.caption.weight(.bold))
                        }
                        .buttonStyle(.bordered)
                    } else {
                        TextField("Direct download URL", text: binding(for: asset))
                            .textFieldStyle(.roundedBorder)
                            .font(.caption2)
                            .disableAutocorrection(true)
                            .textInputAutocapitalization(.never)
                        if (manager.progress[asset.id] ?? 0) > 0 {
                            ProgressView(value: manager.progress[asset.id] ?? 0)
                        }
                        Button(action: { manager.download(asset, urlString: urls[asset.id] ?? asset.configuredURL) }) {
                            Label("Download", systemImage: "arrow.down.circle")
                                .font(.caption.weight(.bold))
                        }
                        .buttonStyle(.bordered)
                    }
                    if manager.isInstalled(asset) && asset.id != "stockfish" {
                        Text(manager.installedPath(asset))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    if let status = manager.message[asset.id], !status.isEmpty {
                        Text(status)
                            .font(.caption2)
                            .foregroundColor(status.hasPrefix("Installed") ? .green : .orange)
                    }
                }
                .padding(12)
                .rahhPanel()
                .cornerRadius(6)
            }
        }
    }

    private func binding(for asset: ChessEngineAsset) -> Binding<String> {
        Binding(
            get: { urls[asset.id] ?? asset.configuredURL },
            set: { urls[asset.id] = $0 }
        )
    }
}


