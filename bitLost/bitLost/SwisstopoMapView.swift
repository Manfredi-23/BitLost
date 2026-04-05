import SwiftUI
import MapKit

class PinAnnotation: MKPointAnnotation {
    var pinID: UUID?
}

struct SwisstopoMapView: UIViewRepresentable {
    var pins: [Pin]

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

        // Add pin annotations
        addAnnotations(to: mapView)

        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {
        // Sync annotations when pins change
        let existingAnnotations = uiView.annotations.compactMap { $0 as? PinAnnotation }
        let existingIDs = Set(existingAnnotations.compactMap { $0.pinID })
        let newIDs = Set(pins.map { $0.id })

        if existingIDs != newIDs {
            uiView.removeAnnotations(existingAnnotations)
            addAnnotations(to: uiView)
        }
    }

    private func addAnnotations(to mapView: MKMapView) {
        for pin in pins {
            let annotation = PinAnnotation()
            annotation.pinID = pin.id
            annotation.title = pin.name
            annotation.subtitle = pin.pinDescription
            annotation.coordinate = CLLocationCoordinate2D(latitude: pin.latitude, longitude: pin.longitude)
            mapView.addAnnotation(annotation)
        }
    }

    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let tileOverlay = overlay as? MKTileOverlay {
                return MKTileOverlayRenderer(tileOverlay: tileOverlay)
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard annotation is PinAnnotation else { return nil }

            let identifier = "PinMarker"
            let view: MKMarkerAnnotationView
            if let dequeuedView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView {
                dequeuedView.annotation = annotation
                view = dequeuedView
            } else {
                view = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            }

            view.markerTintColor = .systemOrange
            view.glyphImage = UIImage(systemName: "mappin.circle.fill")
            view.canShowCallout = true
            view.isDraggable = false
            return view
        }
    }
}
