import Foundation
import MusicKit

@MainActor
final class MusicService: ObservableObject {
    @Published private(set) var authorizationStatus: MusicAuthorization.Status = MusicAuthorization.currentStatus
    @Published private(set) var songs: [Song] = []
    @Published private(set) var currentSong: Song?
    @Published private(set) var isPlaying = false
    @Published var errorMessage: String?

    let player = ApplicationMusicPlayer.shared

    var playbackTime: TimeInterval {
        player.playbackTime
    }

    func requestAuthorization() async {
        authorizationStatus = await MusicAuthorization.request()
    }

    func search(term: String) async {
        let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            songs = []
            return
        }

        guard authorizationStatus == .authorized else {
            errorMessage = "Apple Musicへのアクセスを許可してください。"
            return
        }

        do {
            var request = MusicCatalogSearchRequest(term: trimmed, types: [Song.self])
            request.limit = 15
            let response = try await request.response()
            songs = Array(response.songs)
            errorMessage = nil
        } catch {
            errorMessage = "検索に失敗しました: \(error.localizedDescription)"
        }
    }

    func play(_ song: Song) async {
        guard authorizationStatus == .authorized else {
            errorMessage = "Apple Musicへのアクセスを許可してください。"
            return
        }

        do {
            player.queue = ApplicationMusicPlayer.Queue(for: [song], startingAt: song)
            try await player.play()
            currentSong = song
            isPlaying = true
            errorMessage = nil
        } catch {
            errorMessage = "再生に失敗しました: \(error.localizedDescription)"
        }
    }

    func togglePlayback() async {
        guard currentSong != nil else { return }

        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            do {
                try await player.play()
                isPlaying = true
            } catch {
                errorMessage = "再生に失敗しました: \(error.localizedDescription)"
            }
        }
    }
}
