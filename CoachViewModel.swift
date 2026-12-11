import Foundation
import Combine

@MainActor
final class CoachViewModel: ObservableObject {
    @Published var latestText = ""
    @Published var suggestion = "Maç yayınını başlat; ekrandan okunabilen bilgiler geldikçe burada gösterilecek."
    @Published var detail = "Bu ilk prototip, yayın akışından OCR metni alır. Kart ve iksir sayımı henüz doğrulanmış bir özellik değildir."
    @Published var isReceiving = false
    @Published var deckText = ""

    private var timer: Timer?
    private let sharedDefaults = UserDefaults(suiteName: "group.com.example.RoyaleAICoach")

    func startListening() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.readLatestFrameText() }
        }
    }

    func updateDeck(_ value: String) {
        sharedDefaults?.set(value, forKey: "userDeck")
    }

    private func readLatestFrameText() {
        guard let defaults = sharedDefaults,
              let text = defaults.string(forKey: "latestOCRText"),
              !text.isEmpty else {
            isReceiving = false
            return
        }
        latestText = text
        isReceiving = true
        suggestion = "Ekran metni algılandı"
        detail = "Algılanan metni kontrol et. OCR hatalı okuyabilir; bu nedenle otomatik taktik veya kart sayımı olarak kabul etme."
    }
}
