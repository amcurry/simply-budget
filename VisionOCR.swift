import Vision
import UIKit

func extractLines(from image: UIImage) async throws -> [String] {
    guard let cg = image.cgImage else { return [] }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    let handler = VNImageRequestHandler(cgImage: cg, options: [:])
    try handler.perform([request])
    guard let results = request.results as? [VNRecognizedTextObservation] else { return [] }
    let lines = results.compactMap { $0.topCandidates(1).first?.string }
    return lines
}
