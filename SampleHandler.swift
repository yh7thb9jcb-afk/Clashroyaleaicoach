import ReplayKit
import Vision
import CoreImage

final class SampleHandler: RPBroadcastSampleHandler {
    private let visionQueue = DispatchQueue(label: "royale.coach.vision")
    private let appGroup = "group.com.example.RoyaleAICoach"
    private var lastProcessTime = Date.distantPast

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        UserDefaults(suiteName: appGroup)?.set("Yayın başladı", forKey: "broadcastStatus")
    }

    override func broadcastPaused() {
        UserDefaults(suiteName: appGroup)?.set("Yayın duraklatıldı", forKey: "broadcastStatus")
    }

    override func broadcastResumed() {
        UserDefaults(suiteName: appGroup)?.set("Yayın devam ediyor", forKey: "broadcastStatus")
    }

    override func broadcastFinished() {
        UserDefaults(suiteName: appGroup)?.set("Yayın durduruldu", forKey: "broadcastStatus")
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer,
                                      with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }
        // OCR is intentionally rate-limited to reduce battery and CPU use.
        guard Date().timeIntervalSince(lastProcessTime) > 1.0 else { return }
        lastProcessTime = Date()

        visionQueue.async { [weak self] in
            guard let self,
                  let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["tr-TR", "en-US"]

            do {
                try VNImageRequestHandler(cvPixelBuffer: pixelBuffer).perform([request])
                let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
                let recognizedText = lines.joined(separator: "\n")
                UserDefaults(suiteName: self.appGroup)?.set(recognizedText, forKey: "latestOCRText")
            } catch {
                UserDefaults(suiteName: self.appGroup)?.set("Metin tanıma hatası: \(error.localizedDescription)",
                                                             forKey: "latestOCRText")
            }
        }
    }
}
