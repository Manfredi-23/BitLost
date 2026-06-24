import MapKit
import UIKit

class AmenityAnnotationView: MKAnnotationView {
    static let reuseIdentifier = "AmenityPin"

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        displayPriority = .required
        frame = CGRect(x: 0, y: 0, width: 36, height: 36)
        backgroundColor = .clear
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func configure(for type: AmenityType) {
        guard let original = UIImage(named: type.iconName) else { return }
        let targetSize = CGSize(width: 28, height: 28)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            original.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        image = resized
            .withRenderingMode(.alwaysTemplate)
            .withTintColor(UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1))
    }
}
