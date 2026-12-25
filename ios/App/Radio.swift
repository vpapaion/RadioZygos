import SwiftUI
import AVFoundation
import MediaPlayer

final class Radio: ObservableObject {
    private let player = AVPlayer()
    private var observation: NSKeyValueObservation?
    private var itemObservation: NSKeyValueObservation?
    @Published var active = false
    @Published var status = "Έτοιμο για ακρόαση"

    init() {
        observation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] _, _ in
            DispatchQueue.main.async { self?.refresh() }
        }
        let commands = MPRemoteCommandCenter.shared()
        commands.playCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.start() }
            return .success
        }
        commands.pauseCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.stop() }
            return .success
        }
        commands.togglePlayPauseCommand.addTarget { [weak self] _ in
            DispatchQueue.main.async { self?.toggle() }
            return .success
        }
    }

    func toggle() { active ? stop() : start() }

    func start() {
        guard !active else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback)
            try session.setActive(true)
        } catch {
            status = "Ο ήχος δεν είναι διαθέσιμος"
            return
        }
        let item = AVPlayerItem(url: URL(string: "https://sh.onweb.gr/8870/;")!)
        itemObservation = item.observe(\.status, options: [.new]) { [weak self] _, _ in
            DispatchQueue.main.async { self?.refresh() }
        }
        active = true
        status = "Σύνδεση…"
        player.replaceCurrentItem(with: item)
        player.play()
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: "Ράδιο Ζυγός 100",
            MPMediaItemPropertyArtist: "Τρίκαλα",
            MPNowPlayingInfoPropertyIsLiveStream: true
        ]
    }

    func stop() {
        active = false
        itemObservation = nil
        player.pause()
        player.replaceCurrentItem(with: nil)
        status = "Σε παύση"
        MPNowPlayingInfoCenter.default().nowPlayingInfo?[MPNowPlayingInfoPropertyPlaybackRate] = 0.0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func refresh() {
        guard active else { return }
        if player.currentItem?.status == .failed {
            stop()
            status = "Αδυναμία σύνδεσης · Δοκίμασε ξανά"
        } else if player.timeControlStatus == .paused {
            stop()
        } else {
            status = player.timeControlStatus == .playing ? "Στον αέρα" : "Σύνδεση…"
        }
    }
}

@main
struct ZygosApp: App {
    @StateObject private var radio = Radio()
    var body: some Scene {
        WindowGroup {
            ZStack {
                LinearGradient(colors: [Color(red: 0.08, green: 0.23, blue: 0.32), .black],
                               startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
                ViewThatFits(in: .vertical) {
                    controls
                    ScrollView { controls }
                }
            }.foregroundStyle(.white)
        }
    }
    var controls: some View {
        VStack(spacing: 24) {
            Text("ΤΡΙΚΑΛΑ   /   100 FM").font(.caption.bold()).tracking(3)
            AsyncImage(url: URL(string: "https://cdn.e-radio.gr/logos/gr/big/radiozygostrikala.jpg")) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFit()
                } else {
                    Image(systemName: "antenna.radiowaves.left.and.right").font(.system(size: 66))
                }
            }.frame(width: 190, height: 190).background(.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 35)).accessibilityHidden(true)
            Text("Ράδιο Ζυγός").font(.largeTitle.bold())
            Text(radio.status).foregroundStyle(.mint)
            Button(action: radio.toggle) {
                Image(systemName: radio.active ? "pause.fill" : "play.fill")
                    .font(.largeTitle).foregroundStyle(.black)
                    .frame(width: 94, height: 94).background(.mint, in: Circle())
            }.accessibilityLabel(radio.active ? "Παύση" : "Αναπαραγωγή")
        }.padding().frame(maxWidth: .infinity)
    }
}
