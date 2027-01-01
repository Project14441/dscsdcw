import SwiftUI
import UIKit
import ImageIO

struct AnimatedGIFView: UIViewRepresentable {
    let name: String
    var contentMode: UIView.ContentMode = .scaleAspectFit

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = contentMode
        view.clipsToBounds = true
        view.backgroundColor = .clear
        load(into: view)
        return view
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        if context.coordinator.lastName != name {
            context.coordinator.lastName = name
            load(into: uiView)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    private func load(into view: UIImageView) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "gif", subdirectory: "AnimeClock"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            view.image = UIImage(systemName: "clock")
            return
        }
        var frames: [UIImage] = []
        var duration: TimeInterval = 0
        for index in 0..<CGImageSourceGetCount(source) {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: cgImage))
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any]
            let gif = properties?[kCGImagePropertyGIFDictionary] as? [CFString: Any]
            let delay = (gif?[kCGImagePropertyGIFUnclampedDelayTime] as? NSNumber)?.doubleValue
                ?? (gif?[kCGImagePropertyGIFDelayTime] as? NSNumber)?.doubleValue ?? 0.1
            duration += max(0.04, delay)
        }
        view.animationImages = frames
        view.animationDuration = max(duration, 0.1)
        view.animationRepeatCount = 0
        view.startAnimating()
    }

    final class Coordinator { var lastName: String? }
}
