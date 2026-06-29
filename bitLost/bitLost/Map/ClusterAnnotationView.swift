import MapKit
import UIKit

class ClusterAnnotationView: MKAnnotationView {
    static let reuseIdentifier = "BlockCluster"

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        collisionMode = .circle
        displayPriority = .defaultHigh
        canShowCallout = false
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    override func prepareForDisplay() {
        super.prepareForDisplay()
        alpha = 0
        UIView.animate(withDuration: 0.2) { self.alpha = 1 }
    }

    override var annotation: MKAnnotation? {
        didSet { update() }
    }

    private func update() {
        guard let cluster = annotation as? MKClusterAnnotation else { return }
        let count = cluster.memberAnnotations.count
        let size: CGFloat = count > 20 ? 48 : 40
        image = Self.clusterImage(count: count, size: size)
        frame.size = CGSize(width: size, height: size)
        centerOffset = .zero
    }

    static func clusterImage(count: Int, size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { _ in
            let center = CGPoint(x: size / 2, y: size / 2)
            let side = size / CGFloat(2.0.squareRoot()) - 1
            let rect = CGRect(
                x: center.x - side / 2,
                y: center.y - side / 2,
                width: side,
                height: side
            )

            let path = UIBezierPath(roundedRect: rect, cornerRadius: 4)
            let transform = CGAffineTransform.identity
                .translatedBy(x: center.x, y: center.y)
                .rotated(by: .pi / 4)
                .translatedBy(x: -center.x, y: -center.y)
            path.apply(transform)

            UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1).setFill()
            path.fill()

            let text = "\(count)" as NSString
            let fontSize: CGFloat = count >= 100 ? 11 : 13
            let font = UIFont.monospacedSystemFont(ofSize: fontSize, weight: .bold)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor(red: 0.886, green: 0.949, blue: 0.047, alpha: 1)
            ]
            let textSize = text.size(withAttributes: attrs)
            let textOrigin = CGPoint(
                x: center.x - textSize.width / 2,
                y: center.y - textSize.height / 2
            )
            text.draw(at: textOrigin, withAttributes: attrs)
        }
    }
}
