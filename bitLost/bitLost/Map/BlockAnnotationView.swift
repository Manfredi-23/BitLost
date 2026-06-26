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
        image = UIImage(named: "pin-star")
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
}
