import SwiftUI

struct CoachHomeView: View {
    @StateObject private var coach = CoachViewModel()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.04, blue: 0.09),
                                    Color(red: 0.10, green: 0.045, blue: 0.18)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label("CANLI MAÇ ANALİZİ", systemImage: "dot.radiowaves.left.and.right")
                                .font(.caption.bold())
                                .foregroundStyle(.cyan)
                            Spacer()
                            Circle().fill(coach.isReceiving ? .green : .gray)
                                .frame(width: 8, height: 8)
                            Text(coach.isReceiving ? "YAYIN ALINIYOR" : "BEKLEMEDE")
                                .font(.caption2.bold())
                                .foregroundStyle(.secondary)
                        }
                        Text("Maç ekranını paylaş")
                            .font(.title3.bold())
                        Text("Clash Royale'e geçmeden önce yayını başlat. iOS ekran yayınını senin onayınla açar.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        BroadcastPicker()
                            .frame(height: 48)
                        Text("Ekran yayını iOS'un sistem penceresi üzerinden başlatılır ve istediğin zaman durdurulabilir.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(.cyan.opacity(0.25)))

                    VStack(alignment: .leading, spacing: 12) {
                        Label("KOÇUN ÖNERİSİ", systemImage: "sparkles")
                            .font(.caption.bold())
                            .foregroundStyle(.purple)
                        Text(coach.suggestion)
                            .font(.headline)
                        Text(coach.detail)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("EKRANDAN ALGILANAN YAZILAR")
                            .font(.caption.bold())
                            .foregroundStyle(.cyan)
                        Text(coach.latestText.isEmpty ? "Henüz metin algılanmadı. Yayını başlatınca OCR sonuçları burada görünecek." : coach.latestText)
                            .font(.footnote.monospaced())
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("DESTE NOTLARI")
                            .font(.caption.bold())
                            .foregroundStyle(.cyan)
                        Text("İlk sürümde kartları aşağıya kendin ekleyebilirsin. Görsel kart tanıma ve gerçek maç istatistikleri sonraki geliştirme adımıdır.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("Deste kartların (ör. Şövalye, Oklar, Ateş Topu)", text: $coach.deckText, axis: .vertical)
                            .lineLimit(2...4)
                            .padding(12)
                            .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                            .onChange(of: coach.deckText) { _, value in coach.updateDeck(value) }
                    }
                    .padding(16)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))

                    Text("Bu yardımcı uygulama oyuna müdahale etmez; otomatik hamle yapmaz ve oyun belleğine erişmez.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                }
                .padding(18)
            }
        }
        .onAppear { coach.startListening() }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("ROYALE").font(.system(size: 13, weight: .black, design: .rounded)).tracking(3).foregroundStyle(.cyan)
                Text("AI COACH").font(.system(size: 30, weight: .black, design: .rounded))
            }
            Spacer()
            Image(systemName: "crown.fill")
                .font(.system(size: 26))
                .foregroundStyle(Color(red: 1, green: 0.78, blue: 0.28))
                .padding(14)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
        }
        .padding(.top, 8)
    }
}

#Preview { CoachHomeView() }
