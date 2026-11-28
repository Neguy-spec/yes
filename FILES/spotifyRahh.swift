import AuthenticationServices
import Combine
import Foundation
import Security
import SwiftUI
import UIKit

struct SpotifyTrack: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let uri: String
    let artist: String
    let imageURL: String?
}

final class SpotifyController: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    @Published var clientID: String {
        didSet { UserDefaults.standard.set(clientID, forKey: "spotifyClientID") }
    }
    @Published private(set) var isConnected: Bool = false
    @Published private(set) var likedSongs: [SpotifyTrack] = []
    @Published private(set) var currentTrack: SpotifyTrack?
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var status: String = "Optional: connect Spotify to play your liked songs here."
    @Published private(set) var errorMessage: String?
    @Published private(set) var isWorking: Bool = false

    private var accessToken: String?
    private var refreshToken: String?
    private var pendingVerifier: String?
    private var pendingState: String?
    private var authSession: ASWebAuthenticationSession?

    private let redirectURI = "cubething://spotify-callback"
    private let scope = "user-read-private user-library-read user-read-playback-state user-modify-playback-state"

    override init() {
        let defaults = UserDefaults.standard
        self.clientID = defaults.string(forKey: "spotifyClientID") ?? ""
        self.accessToken = defaults.string(forKey: "spotifyAccessToken")
        self.refreshToken = defaults.string(forKey: "spotifyRefreshToken")
        super.init()
        self.isConnected = accessToken != nil
        if isConnected {
            status = "Spotify token found. Pulling your liked songs…"
            fetchLikedSongs()
            fetchPlayback()
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes.flatMap(\.windows).first { $0.isKeyWindow }
        return window ?? ASPresentationAnchor()
    }

    func signIn() {
        guard !clientID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            presentError("Add your Spotify Client ID first. Create a free app in the Spotify Developer Dashboard and register cubething://spotify-callback as a redirect URI.")
            return
        }

        let verifier = PKCE.verifier()
        let state = PKCE.verifier()
        pendingVerifier = verifier
        pendingState = state

        var components = URLComponents(string: "https://accounts.spotify.com/authorize")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "scope", value: scope),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge", value: PKCE.challenge(verifier))
        ]
        guard let url = components?.url else {
            presentError("Could not build the Spotify sign-in URL.")
            return
        }

        let session = ASWebAuthenticationSession(url: url, callbackURLScheme: "cubething") { [weak self] callbackURL, error in
            guard let self else { return }
            if let error {
                DispatchQueue.main.async { self.presentError(error.localizedDescription) }
                return
            }
            guard let callbackURL,
                  let queryItems = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?.queryItems,
                  let code = queryItems.first(where: { $0.name == "code" })?.value,
                  let returnedState = queryItems.first(where: { $0.name == "state" })?.value else {
                DispatchQueue.main.async { self.presentError("Spotify did not return an authorization code.") }
                return
            }
            guard returnedState == self.pendingState else {
                DispatchQueue.main.async { self.presentError("Spotify sign-in state did not match. Try again.") }
                return
            }
            self.exchange(code: code, verifier: verifier)
        }
        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = false
        authSession = session
        DispatchQueue.main.async {
            self.status = "Opening Spotify sign-in…"
            self.errorMessage = nil
        }
        session.start()
    }

    func logout() {
        accessToken = nil
        refreshToken = nil
        UserDefaults.standard.removeObject(forKey: "spotifyAccessToken")
        UserDefaults.standard.removeObject(forKey: "spotifyRefreshToken")
        likedSongs = []
        currentTrack = nil
        isPlaying = false
        isConnected = false
        status = "Disconnected. Cubing still works without Spotify."
    }

    func fetchLikedSongs() {
        withToken { [weak self] token in
            guard let self, let token else {
                DispatchQueue.main.async { self?.presentError("Connect Spotify first.") }
                return
            }
            DispatchQueue.main.async { self.isWorking = true }
            guard let url = URL(string: "https://api.spotify.com/v1/me/tracks?limit=50&offset=0") else { return }
            var request = URLRequest(url: url)
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async { self.isWorking = false }
                if let error {
                    DispatchQueue.main.async { self.presentError(error.localizedDescription) }
                    return
                }
                guard let http = response as? HTTPURLResponse else {
                    DispatchQueue.main.async { self.presentError("Spotify returned no response.") }
                    return
                }
                guard http.statusCode == 200, let data else {
                    DispatchQueue.main.async { self.presentError(SpotifyController.apiMessage(data: data, status: http.statusCode)) }
                    return
                }
                do {
                    let decoded = try JSONDecoder().decode(LikedResponse.self, from: data)
                    let tracks = decoded.items.compactMap { item -> SpotifyTrack? in
                        guard let id = item.track.id, !item.track.uri.isEmpty else { return nil }
                        return SpotifyTrack(
                            id: id,
                            name: item.track.name,
                            uri: item.track.uri,
                            artist: item.track.artists?.first?.name ?? "Unknown artist",
                            imageURL: item.track.album?.images?.first?.url
                        )
                    }
                    DispatchQueue.main.async {
                        self.likedSongs = tracks
                        self.status = "\(tracks.count) liked songs ready."
                    }
                } catch {
                    DispatchQueue.main.async { self.presentError("Could not read Spotify liked songs: \(error.localizedDescription)") }
                }
            }.resume()
        }
    }

    func fetchPlayback() {
        withToken { [weak self] token in
            guard let self, let token,
                  let url = URL(string: "https://api.spotify.com/v1/me/player") else { return }
            var request = URLRequest(url: url)
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            URLSession.shared.dataTask(with: request) { data, response, error in
                if error != nil { return }
                guard let http = response as? HTTPURLResponse else { return }
                if http.statusCode == 204 {
                    DispatchQueue.main.async {
                        self.currentTrack = nil
                        self.isPlaying = false
                    }
                    return
                }
                guard http.statusCode == 200, let data,
                      let playback = try? JSONDecoder().decode(PlaybackResponse.self, from: data) else { return }
                DispatchQueue.main.async {
                    self.isPlaying = playback.isPlaying
                    if let item = playback.item, let id = item.id {
                        self.currentTrack = SpotifyTrack(
                            id: id,
                            name: item.name,
                            uri: item.uri,
                            artist: item.artists?.first?.name ?? "Unknown artist",
                            imageURL: item.album?.images?.first?.url
                        )
                    }
                }
            }.resume()
        }
    }

    func play(_ track: SpotifyTrack) {
        let body = PlayRequest(uris: [track.uri])
        sendPlayerCommand(
            path: "/v1/me/player/play",
            method: "PUT",
            body: body,
            success: "Playing \(track.name)"
        )
    }

    func resume() {
        sendPlayerCommand(path: "/v1/me/player/play", method: "PUT", body: nil as EmptyRequest?, success: "Resumed playback")
    }

    func pause() {
        sendPlayerCommand(path: "/v1/me/player/pause", method: "PUT", body: nil as EmptyRequest?, success: "Paused")
    }

    func next() {
        sendPlayerCommand(path: "/v1/me/player/next", method: "POST", body: nil as EmptyRequest?, success: "Next track")
    }

    func previous() {
        sendPlayerCommand(path: "/v1/me/player/previous", method: "POST", body: nil as EmptyRequest?, success: "Previous track")
    }

    private func exchange(code: String, verifier: String) {
        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let fields = [
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": redirectURI,
            "client_id": clientID,
            "code_verifier": verifier
        ]
        request.httpBody = fields.map { "\($0.key)=\(SpotifyController.formEncode($0.value))" }
            .joined(separator: "&")
            .data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error {
                DispatchQueue.main.async { self.presentError(error.localizedDescription) }
                return
            }
            guard let http = response as? HTTPURLResponse, http.statusCode == 200, let data else {
                DispatchQueue.main.async { self.presentError(SpotifyController.apiMessage(data: data, status: (response as? HTTPURLResponse)?.statusCode ?? 0)) }
                return
            }
            do {
                let token = try JSONDecoder().decode(TokenResponse.self, from: data)
                DispatchQueue.main.async {
                    self.apply(token: token)
                    self.status = "Connected. Loading your library…"
                    self.fetchLikedSongs()
                    self.fetchPlayback()
                }
            } catch {
                DispatchQueue.main.async { self.presentError("Could not read Spotify token: \(error.localizedDescription)") }
            }
        }.resume()
    }

    private func refreshAccessToken(completion: @escaping (String?) -> Void) {
        guard let refreshToken else {
            completion(nil)
            return
        }
        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let fields = [
            "grant_type": "refresh_token",
            "refresh_token": refreshToken,
            "client_id": clientID
        ]
        request.httpBody = fields.map { "\($0.key)=\(SpotifyController.formEncode($0.value))" }
            .joined(separator: "&")
            .data(using: .utf8)
        URLSession.shared.dataTask(with: request) { data, response, error in
            guard error == nil,
                  let http = response as? HTTPURLResponse,
                  http.statusCode == 200,
                  let data,
                  let token = try? JSONDecoder().decode(TokenResponse.self, from: data) else {
                completion(nil)
                return
            }
            DispatchQueue.main.async {
                self.apply(token: token)
                completion(self.accessToken)
            }
        }.resume()
    }

    private func withToken(_ completion: @escaping (String?) -> Void) {
        if let accessToken {
            completion(accessToken)
        } else if refreshToken != nil {
            refreshAccessToken(completion: completion)
        } else {
            completion(nil)
        }
    }

    private func sendPlayerCommand<B: Encodable>(path: String, method: String, body: B?, success: String) {
        withToken { [weak self] token in
            guard let self, let token else {
                DispatchQueue.main.async { self?.presentError("Connect Spotify first.") }
                return
            }
            guard let url = URL(string: "https://api.spotify.com\(path)") else { return }
            var request = URLRequest(url: url)
            request.httpMethod = method
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            if let body {
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.httpBody = try? JSONEncoder().encode(body)
            }
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    if let error {
                        self.presentError(error.localizedDescription)
                        return
                    }
                    let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                    guard status == 200 || status == 202 || status == 204 else {
                        self.presentError(SpotifyController.apiMessage(data: data, status: status))
                        return
                    }
                    self.status = success
                    self.fetchPlayback()
                }
            }.resume()
        }
    }

    private func apply(token: TokenResponse) {
        accessToken = token.accessToken
        if let refresh = token.refreshToken {
            refreshToken = refresh
            UserDefaults.standard.set(refresh, forKey: "spotifyRefreshToken")
        }
        UserDefaults.standard.set(token.accessToken, forKey: "spotifyAccessToken")
        isConnected = true
        errorMessage = nil
    }

    private func presentError(_ message: String) {
        errorMessage = message
        status = "Spotify needs attention. Cubing still works without it."
    }

    private static func formEncode(_ value: String) -> String {
        let allowed = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~"
        var output = ""
        for byte in Array(value.utf8) {
            let character = Character(UnicodeScalar(byte))
            if allowed.contains(character) {
                output.append(character)
            } else {
                output.append(String(format: "%%%02X", Int(byte)))
            }
        }
        return output
    }

    private static func apiMessage(data: Data?, status: Int) -> String {
        if let data,
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let message = json["error"] as? [String: Any],
           let reason = message["message"] as? String {
            return "\(status): \(reason)"
        }
        return "Spotify request failed with status \(status). Check sign-in, Premium, and an active device."
    }
}

private struct TokenResponse: Codable {
    let accessToken: String
    let refreshToken: String?
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
    }
}

private struct LikedResponse: Codable {
    let items: [LikedItem]
}

private struct LikedItem: Codable {
    let track: SpotifyTrackPayload
}

private struct SpotifyTrackPayload: Codable {
    let id: String?
    let name: String
    let uri: String
    let artists: [SpotifyArtist]?
    let album: SpotifyAlbum?
}

private struct SpotifyArtist: Codable {
    let name: String
}

private struct SpotifyAlbum: Codable {
    let images: [SpotifyImage]?
}

private struct SpotifyImage: Codable {
    let url: String
}

private struct PlaybackResponse: Codable {
    let isPlaying: Bool
    let item: SpotifyTrackPayload?
    enum CodingKeys: String, CodingKey {
        case isPlaying = "is_playing"
        case item
    }
}

private struct PlayRequest: Encodable {
    let uris: [String]
}

private struct EmptyRequest: Encodable {}

private enum PKCE {
    static func verifier() -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        if status != errSecSuccess {
            bytes = Array(UUID().uuidString.utf8)
        }
        return base64URL(bytes)
    }

    static func challenge(_ verifier: String) -> String {
        base64URL(SHA256Digest.hash(Array(verifier.utf8)))
    }

    private static func base64URL(_ bytes: [UInt8]) -> String {
        Data(bytes)
            .base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

private enum SHA256Digest {
    static func hash(_ message: [UInt8]) -> [UInt8] {
        var state: [UInt32] = [
            0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
            0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
        ]
        let constants: [UInt32] = [
            0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5,
            0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
            0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
            0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
            0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
            0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
            0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
            0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
            0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
            0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
            0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
            0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
            0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
            0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
            0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
            0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
        ]

        var padded = message
        let bitLength = UInt64(message.count) * 8
        padded.append(0x80)
        while padded.count % 64 != 56 {
            padded.append(0)
        }
        for shift in stride(from: 56, through: 0, by: -8) {
            padded.append(UInt8(truncatingIfNeeded: bitLength >> UInt64(shift)))
        }

        for chunkStart in stride(from: 0, to: padded.count, by: 64) {
            var words = [UInt32](repeating: 0, count: 64)
            for index in 0..<16 {
                let offset = chunkStart + index * 4
                words[index] = (UInt32(padded[offset]) << 24)
                    | (UInt32(padded[offset + 1]) << 16)
                    | (UInt32(padded[offset + 2]) << 8)
                    | UInt32(padded[offset + 3])
            }
            for index in 16..<64 {
                let s0 = rotate(words[index - 15], by: 7)
                    ^ rotate(words[index - 15], by: 18)
                    ^ (words[index - 15] >> 3)
                let s1 = rotate(words[index - 2], by: 17)
                    ^ rotate(words[index - 2], by: 19)
                    ^ (words[index - 2] >> 10)
                words[index] = words[index - 16] &+ s0 &+ words[index - 7] &+ s1
            }

            var a = state[0], b = state[1], c = state[2], d = state[3]
            var e = state[4], f = state[5], g = state[6], h = state[7]
            for index in 0..<64 {
                let s1 = rotate(e, by: 6) ^ rotate(e, by: 11) ^ rotate(e, by: 25)
                let choice = (e & f) ^ ((~e) & g)
                let temp1 = h &+ s1 &+ choice &+ constants[index] &+ words[index]
                let s0 = rotate(a, by: 2) ^ rotate(a, by: 13) ^ rotate(a, by: 22)
                let majority = (a & b) ^ (a & c) ^ (b & c)
                let temp2 = s0 &+ majority
                h = g
                g = f
                f = e
                e = d &+ temp1
                d = c
                c = b
                b = a
                a = temp1 &+ temp2
            }
            state[0] = state[0] &+ a
            state[1] = state[1] &+ b
            state[2] = state[2] &+ c
            state[3] = state[3] &+ d
            state[4] = state[4] &+ e
            state[5] = state[5] &+ f
            state[6] = state[6] &+ g
            state[7] = state[7] &+ h
        }

        var result: [UInt8] = []
        for value in state {
            result.append(UInt8(truncatingIfNeeded: value >> 24))
            result.append(UInt8(truncatingIfNeeded: value >> 16))
            result.append(UInt8(truncatingIfNeeded: value >> 8))
            result.append(UInt8(truncatingIfNeeded: value))
        }
        return result
    }

    private static func rotate(_ value: UInt32, by amount: UInt32) -> UInt32 {
        (value >> amount) | (value << (32 - amount))
    }
}

struct SpotifyView: View {
    @EnvironmentObject private var spotify: SpotifyController

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    headerCard
                    if spotify.isConnected {
                        nowPlayingCard
                        controlsCard
                        libraryCard
                    } else {
                        connectCard
                    }
                    if let error = spotify.errorMessage {
                        errorCard(error)
                    }
                    noteCard
                }
                .padding()
            }
            .navigationTitle("Songs")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Optional Spotify Player", systemImage: "music.note")
                .font(.headline)
                .foregroundColor(.green)
            Text(spotify.status)
                .font(.caption)
                .foregroundColor(.secondary)
            if spotify.isWorking {
                ProgressView()
                    .scaleEffect(0.8, anchor: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.green.opacity(0.10))
        .cornerRadius(16)
    }

    private var connectCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Spotify Client ID", text: $spotify.clientID)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)

            Button(action: { spotify.signIn() }) {
                Label("Connect Spotify", systemImage: "person.crop.circle.badge.checkmark")
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(13)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("Use your own free Spotify Developer app:")
                    .font(.caption.weight(.bold))
                Text("1. Create an app at developer.spotify.com.\n2. Add cubething://spotify-callback as a redirect URI.\n3. Paste the Client ID above and sign in. Playback needs Premium and an active device.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var nowPlayingCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.green.opacity(0.18))
                    .frame(width: 58, height: 58)
                if let urlString = spotify.currentTrack?.imageURL, let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image): image.resizable().scaledToFill().frame(width: 58, height: 58).clipped().cornerRadius(12)
                        default: Image(systemName: "music.note").foregroundColor(.green)
                        }
                    }
                } else {
                    Image(systemName: "music.note")
                        .font(.title2)
                        .foregroundColor(.green)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(spotify.currentTrack?.name ?? "Nothing playing")
                    .font(.subheadline.weight(.bold))
                Text(spotify.currentTrack?.artist ?? "Tap a liked song")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Label(spotify.isPlaying ? "Playing" : "Paused", systemImage: spotify.isPlaying ? "waveform" : "pause.circle")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(spotify.isPlaying ? .green : .orange)
            }
            Spacer()
            Button(action: { spotify.fetchPlayback() }) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.subheadline)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var controlsCard: some View {
        HStack(spacing: 8) {
            controlButton(title: "Previous", symbol: "backward.fill") { spotify.previous() }
            controlButton(title: spotify.isPlaying ? "Pause" : "Play", symbol: spotify.isPlaying ? "pause.fill" : "play.fill") {
                if spotify.isPlaying { spotify.pause() } else { spotify.resume() }
            }
            controlButton(title: "Next", symbol: "forward.fill") { spotify.next() }
        }
    }

    private func controlButton(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.title3)
                Text(title)
                    .font(.caption2.weight(.bold))
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Color.green.opacity(0.14))
            .foregroundColor(.green)
            .cornerRadius(13)
        }
    }

    private var libraryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Liked Songs", systemImage: "heart.fill")
                    .font(.subheadline.weight(.bold))
                Spacer()
                Button(action: { spotify.fetchLikedSongs() }) {
                    Label("Refresh", systemImage: "arrow.triangle.2.circlepath")
                        .font(.caption2.weight(.bold))
                }
                Button(action: { spotify.logout() }) {
                    Text("Log Out")
                        .font(.caption2.weight(.bold))
                }
            }

            if spotify.likedSongs.isEmpty {
                Text("No liked songs loaded yet.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(spotify.likedSongs) { track in
                        HStack(spacing: 10) {
                            Image(systemName: "music.note")
                                .foregroundColor(.green)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(track.name)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                                Text(track.artist)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button(action: { spotify.play(track) }) {
                                Image(systemName: "play.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.green)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(10)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    }
                }
            }
        }
    }

    private func errorCard(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text(message)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.orange.opacity(0.12))
        .cornerRadius(14)
    }

    private var noteCard: some View {
        Text("Spotify login is optional. All cubing, chess, and training features work with or without an account.")
            .font(.caption2)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
