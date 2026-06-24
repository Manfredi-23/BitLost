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
        image = Self.starImage(size: 24)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    static func starImage(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { _ in
            let center = CGPoint(x: size / 2, y: size / 2)
            let outerRadius = size / 2
            let innerRadius = size / 5
            let points = 4

            let path = UIBezierPath()
            for i in 0..<(points * 2) {
                let radius = i.isMultiple(of: 2) ? outerRadius : innerRadius
                let angle = (CGFloat(i) * .pi / CGFloat(points)) - (.pi / 2)
                let point = CGPoint(
                    x: center.x + radius * cos(angle),
                    y: center.y + radius * sin(angle)
                )
                if i == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.close()

            UIColor(red: 0.886, green: 0.949, blue: 0.047, alpha: 1).setFill()
            UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1).setStroke()
            path.lineWidth = 1.5
            path.fill()
            path.stroke()
        }
    }
}
