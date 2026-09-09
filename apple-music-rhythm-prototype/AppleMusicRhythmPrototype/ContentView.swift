import SwiftUI
import MusicKit

struct ContentView: View {
    @StateObject private var music = MusicService()
    @StateObject private var game = GameViewModel()
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    authorizationCard
                    searchCard
                    nowPlayingCard
                    timingCard
                    judgementCard
                    tapPads
                }
                .padding()
            }
            .navigationTitle("Rhythm Prototype")
            .task {
                if music.authorizationStatus != .authorized {
                    await music.requestAuthorization()
                }
            }
            .alert(
                "Apple Music",
                isPresented: Binding(
                    get: { music.errorMessage != nil },
                    set: { if !$0 { music.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    music.errorMessage = nil
                }
            } message: {
                Text(music.errorMessage ?? "")
            }
        }
    }

    private var authorizationCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Apple Music")
                    .font(.headline)
                Text(authorizationText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if music.authorizationStatus != .authorized {
                Button("許可") {
                    Task { await music.requestAuthorization() }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var searchCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("曲を選ぶ")
                .font(.headline)

            HStack {
                TextField("曲名 / アーティスト", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit { search() }

                Button("検索") { search() }
                    .buttonStyle(.borderedProminent)
            }

            if !music.songs.isEmpty {
                VStack(spacing: 8) {
                    ForEach(Array(music.songs.prefix(10))) { song in
                        Button {
                            Task { await music.play(song) }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(song.title)
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(1)
                                    Text(song.artistName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "play.fill")
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.vertical, 6)
                    }
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var nowPlayingCard: some View {
        if let song = music.currentSong {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("NOW PLAYING")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                    Text(song.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(song.artistName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                Button {
                    Task { await music.togglePlayback() }
                } label: {
                    Image(systemName: music.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var timingCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("BPM")
                    .font(.headline)
                Spacer()
                Text("\(Int(game.bpm))")
                    .monospacedDigit()
            }
            Slider(value: $game.bpm, in: 60...220, step: 1)

            HStack {
                Text("Latency offset")
                    .font(.headline)
                Spacer()
                Text("\(Int(game.latencyOffsetMilliseconds)) ms")
                    .monospacedDigit()
            }
            Slider(value: $game.latencyOffsetMilliseconds, in: -250...250, step: 5)

            Text("Bluetoothイヤホンなどで判定が常に早い/遅い場合に補正します。最初は0 msで試してください。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var judgementCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(game.judgement.rawValue)
                    .font(.largeTitle.bold())
                if game.judgement != .free {
                    Text(String(format: "%+.0f ms", game.timingErrorMilliseconds))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("COMBO \(game.combo)")
                    .font(.headline.monospacedDigit())
                Text("L \(game.leftCount)  /  R \(game.rightCount)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var tapPads: some View {
        HStack(spacing: 12) {
            tapButton(side: .left, label: "LEFT", systemImage: "arrow.left")
            tapButton(side: .right, label: "RIGHT", systemImage: "arrow.right")
        }
    }

    private func tapButton(side: GameViewModel.Side, label: String, systemImage: String) -> some View {
        Button {
            game.tap(
                side,
                playbackTime: music.playbackTime,
                hasSong: music.currentSong != nil
            )
        } label: {
            VStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 34, weight: .bold))
                Text(label)
                    .font(.title2.bold())
            }
            .frame(maxWidth: .infinity)
            .frame(height: 170)
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderedProminent)
        .tint(side == .left ? .indigo : .orange)
    }

    private var authorizationText: String {
        switch music.authorizationStatus {
        case .authorized:
            return "アクセス許可済み"
        case .denied:
            return "アクセスが拒否されています"
        case .restricted:
            return "この端末ではアクセスが制限されています"
        case .notDetermined:
            return "アクセス許可が必要です"
        @unknown default:
            return "状態を確認できません"
        }
    }

    private func search() {
        Task { await music.search(term: searchText) }
    }
}
