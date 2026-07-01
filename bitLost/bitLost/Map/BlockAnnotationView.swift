import MapKit
import UIKit

class BlockAnnotationView: MKAnnotationView {
    static let reuseIdentifier = "BlockPin"

    private static let mocha = UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1)
    private static let chartreuse = UIColor(red: 0.886, green: 0.949, blue: 0.047, alpha: 1)
    /// Opacity for a block whose climbs have all been logged.
    private static let dimmedAlpha: CGFloat = 0.5

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        clusteringIdentifier = "block-cluster"
        collisionMode = .circle
        displayPriority = .defaultHigh
        canShowCallout = false
        backgroundColor = .clear
        updateAppearance()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    override var annotation: MKAnnotation? {
        didSet { updateAppearance() }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        clusteringIdentifier = "block-cluster"
    }

    override func prepareForDisplay() {
        super.prepareForDisplay()
        updateAppearance()
        let target = alpha
        alpha = 0
        UIView.animate(withDuration: 0.2) { self.alpha = target }
    }

    /// Redraw after the underlying annotation's favorite/sent flags were
    /// mutated in place (the annotation object identity is unchanged, so
    /// `annotation`'s `didSet` does not fire).
    func refresh() {
        let block = annotation as? BlockAnnotation
        image = Self.pinImage(hasFavorite: block?.hasFavorite ?? false)
        UIView.animate(withDuration: 0.2) {
            self.alpha = (block?.allSent ?? false) ? Self.dimmedAlpha : 1
        }
    }

    private func updateAppearance() {
        let block = annotation as? BlockAnnotation
        image = Self.pinImage(hasFavorite: block?.hasFavorite ?? false)
        alpha = (block?.allSent ?? false) ? Self.dimmedAlpha : 1
    }

    static func pinImage(hasFavorite: Bool) -> UIImage? {
        guard let base = UIImage(named: "pin-star") else { return nil }
        guard hasFavorite else { return base }

        let pinSize: CGFloat = 24
        let badgeSize: CGFloat = 14
        // Expand the canvas so the corner badge isn't clipped; the pin stays
        // centered so its anchor point still lines up with the coordinate.
        let canvas = CGSize(width: pinSize + badgeSize, height: pinSize + badgeSize)

        let renderer = UIGraphicsImageRenderer(size: canvas)
        return renderer.image { _ in
            let pinOrigin = CGPoint(x: (canvas.width - pinSize) / 2,
                                    y: (canvas.height - pinSize) / 2)
            base.draw(in: CGRect(origin: pinOrigin, size: CGSize(width: pinSize, height: pinSize)))

            drawBadge(symbol: "bookmark.fill",
                      in: CGRect(x: 0, y: 0, width: badgeSize, height: badgeSize))
        }
    }

    private static func drawBadge(symbol: String, in rect: CGRect) {
        let circle = UIBezierPath(ovalIn: rect)
        mocha.setFill()
        circle.fill()

        let inset = rect.insetBy(dx: rect.width * 0.26, dy: rect.height * 0.26)
        let config = UIImage.SymbolConfiguration(pointSize: inset.height, weight: .bold)
        guard let glyph = UIImage(systemName: symbol, withConfiguration: config)?
            .withTintColor(chartreuse, renderingMode: .alwaysOriginal) else { return }

        // Fit the glyph inside the inset while preserving its aspect ratio.
        let aspect = glyph.size.width / max(glyph.size.height, 1)
        var drawRect = inset
        if aspect > 1 {
            let h = inset.width / aspect
            drawRect = CGRect(x: inset.minX, y: inset.midY - h / 2, width: inset.width, height: h)
        } else {
            let w = inset.height * aspect
            drawRect = CGRect(x: inset.midX - w / 2, y: inset.minY, width: w, height: inset.height)
        }
        glyph.draw(in: drawRect)
    }
}
