import SwiftUI
import MapKit

struct SwisstopoMapView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator

        // Configure swisstopo tile overlay
        let template = "https://wmts.geo.admin.ch/1.0.0/ch.swisstopo.pixelkarte-farbe/default/current/3857/{z}/{x}/{y}.jpeg"
        let overlay = MKTileOverlay(urlTemplate: template)
        overlay.canReplaceMapContent = true
        overlay.maximumZ = 18
        overlay.minimumZ = 7
        mapView.addOverlay(overlay, level: .aboveLabels)

        // Center on Chironico
        let chironico = CLLocationCoordinate2D(latitude: 46.4544, longitude: 8.8147)
        let region = MKCoordinateRegion(
            center: chironico,
            latitudinalMeters: 3000,
            longitudinalMeters: 3000
        )
        mapView.setRegion(region, animated: false)

        // Constrain camera to ~2 km x 2 km bounding box around Chironico
        let boundaryRegion = MKCoordinateRegion(
            center: chironico,
            latitudinalMeters: 4000,
            longitudinalMeters: 4000
        )
        let cameraBoundary = MKMapView.CameraBoundary(coordinateRegion: boundaryRegion)
        mapView.setCameraBoundary(cameraBoundary, animated: false)

        // Allow zoom but keep it within reasonable range
        let zoomRange = MKMapView.CameraZoomRange(minCenterCoordinateDistance: 200, maxCenterCoordinateDistance: 8000)
        mapView.setCameraZoomRange(zoomRange, animated: false)

        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {}

    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let tileOverlay = overlay as? MKTileOverlay {
                return MKTileOverlayRenderer(tileOverlay: tileOverlay)
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
