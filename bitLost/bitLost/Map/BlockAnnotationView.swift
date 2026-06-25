import MapKit
import UIKit

class BlockAnnotationView: MKAnnotationView {
    static let reuseIdentifier = "BlockPin"

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        clusteringIdentifier = "block-cluster"
        collisionMode = .circle
        displayPriority = .defaultHigh
        canShowCallout = false
        frame = CGRect(x: 0, y: 0, width: 24, height: 24)
        backgroundColor = .clear
        image = Self.diamondImage(size: 24)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        clusteringIdentifier = "block-cluster"
    }

    override func prepareForDisplay() {
        super.prepareForDisplay()
        alpha = 0
        UIView.animate(withDuration: 0.2) { self.alpha = 1 }
    }

    static func diamondImage(size: CGFloat) -> UIImage {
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

            let path = UIBezierPath(roundedRect: rect, cornerRadius: 3)

            let transform = CGAffineTransform.identity
                .translatedBy(x: center.x, y: center.y)
                .rotated(by: .pi / 4)
                .translatedBy(x: -center.x, y: -center.y)
            path.apply(transform)

            UIColor(red: 0.886, green: 0.949, blue: 0.047, alpha: 1).setFill()
            UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1).setStroke()
            path.lineWidth = 1.5
            path.fill()
            path.stroke()
        }
    }
}
