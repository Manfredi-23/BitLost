import SwiftUI
import MapKit

struct SwisstopoMapView: UIViewRepresentable {
    var blocks: [Block]
    var amenities: [AmenityPin]
    var selectedClimb: Climb?
    var layer: MapLayer
    var onBlockTapped: ((UUID) -> Void)?

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator

        mapView.register(BlockAnnotationView.self, forAnnotationViewWithReuseIdentifier: BlockAnnotationView.reuseIdentifier)
        mapView.register(AmenityAnnotationView.self, forAnnotationViewWithReuseIdentifier: AmenityAnnotationView.reuseIdentifier)

        context.coordinator.currentLayerId = layer.rawValue
        addTileOverlay(to: mapView, layerId: layer.rawValue)

        let chironico = CLLocationCoordinate2D(latitude: 46.4217, longitude: 8.8518)
        let region = MKCoordinateRegion(center: chironico, latitudinalMeters: 4000, longitudinalMeters: 4000)
        mapView.setRegion(region, animated: false)

        let boundaryRegion = MKCoordinateRegion(center: chironico, latitudinalMeters: 10000, longitudinalMeters: 10000)
        mapView.setCameraBoundary(MKMapView.CameraBoundary(coordinateRegion: boundaryRegion), animated: false)
        mapView.setCameraZoomRange(MKMapView.CameraZoomRange(minCenterCoordinateDistance: 300, maxCenterCoordinateDistance: 20000), animated: false)

        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {
        context.coordinator.onBlockTapped = onBlockTapped

        if context.coordinator.currentLayerId != layer.rawValue {
            uiView.removeOverlays(uiView.overlays.filter { $0 is MKTileOverlay })
            addTileOverlay(to: uiView, layerId: layer.rawValue)
            context.coordinator.currentLayerId = layer.rawValue
        }

        let existingBlocks = uiView.annotations.compactMap { $0 as? BlockAnnotation }
        let existingBlockIds = Set(existingBlocks.compactMap { $0.blockId })

        let targetBlocks: [Block]
        if let selected = selectedClimb, let block = selected.block {
            targetBlocks = [block]
        } else {
            targetBlocks = blocks
        }
        let targetIds = Set(targetBlocks.map { $0.id })

        if existingBlockIds != targetIds {
            uiView.removeAnnotations(existingBlocks)
            for block in targetBlocks {
                let annotation = BlockAnnotation()
                annotation.blockId = block.id
                annotation.blockNumber = block.number
                let climbs = block.climbs.sorted { $0.name < $1.name }
                annotation.climbNames = climbs.map { $0.name }
                let climbSummary = climbs.prefix(4).map { "\($0.name) (\($0.grade))" }.joined(separator: ", ")
                annotation.title = "Block \(block.number)"
                annotation.subtitle = climbs.count > 4
                    ? "\(climbSummary) +\(climbs.count - 4) more"
                    : climbSummary
                annotation.coordinate = CLLocationCoordinate2D(latitude: block.latitude, longitude: block.longitude)
                uiView.addAnnotation(annotation)
            }
        }

        let existingAmenities = uiView.annotations.compactMap { $0 as? AmenityAnnotation }
        uiView.removeAnnotations(existingAmenities)
        for amenity in amenities {
            let annotation = AmenityAnnotation()
            annotation.amenityType = amenity.type
            annotation.title = amenity.name
            annotation.coordinate = amenity.coordinate
            uiView.addAnnotation(annotation)
        }

        if let selected = selectedClimb, let block = selected.block {
            let region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: block.latitude, longitude: block.longitude),
                latitudinalMeters: 500,
                longitudinalMeters: 500
            )
            uiView.setRegion(region, animated: true)
        }
    }

    private func addTileOverlay(to mapView: MKMapView, layerId: String) {
        let template = "https://wmts.geo.admin.ch/1.0.0/\(layerId)/default/current/3857/{z}/{x}/{y}.jpeg"
        let overlay = MKTileOverlay(urlTemplate: template)
        overlay.canReplaceMapContent = true
        overlay.minimumZ = 7
        let isAerial = layerId == MapLayer.aerial.rawValue
        overlay.maximumZ = isAerial ? 20 : 17
        mapView.addOverlay(overlay, level: .aboveLabels)
    }

    class Coordinator: NSObject, MKMapViewDelegate {
        var currentLayerId: String = MapLayer.base.rawValue
        var onBlockTapped: ((UUID) -> Void)?

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let tileOverlay = overlay as? MKTileOverlay {
                return MKTileOverlayRenderer(tileOverlay: tileOverlay)
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let blockAnnotation = annotation as? BlockAnnotation {
                return mapView.dequeueReusableAnnotationView(withIdentifier: BlockAnnotationView.reuseIdentifier, for: blockAnnotation) as? BlockAnnotationView
            }

            if let amenityAnnotation = annotation as? AmenityAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: AmenityAnnotationView.reuseIdentifier, for: amenityAnnotation) as? AmenityAnnotationView
                view?.configure(for: amenityAnnotation.amenityType)
                return view
            }

            if let cluster = annotation as? MKClusterAnnotation {
                let view = MKMarkerAnnotationView(annotation: cluster, reuseIdentifier: "cluster")
                let blockNumbers = cluster.memberAnnotations
                    .compactMap { ($0 as? BlockAnnotation)?.blockNumber }
                    .sorted()
                view.markerTintColor = UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1)
                view.titleVisibility = .visible
                if let first = blockNumbers.first, let last = blockNumbers.last, first != last {
                    view.glyphText = "\(first)-\(last)"
                }
                return view
            }

            return nil
        }

        func mapView(_ mapView: MKMapView, clusterAnnotationForMemberAnnotations memberAnnotations: [MKAnnotation]) -> MKClusterAnnotation {
            MKClusterAnnotation(memberAnnotations: memberAnnotations)
        }

        func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
            if let blockAnnotation = annotation as? BlockAnnotation, let blockId = blockAnnotation.blockId {
                onBlockTapped?(blockId)
                mapView.deselectAnnotation(blockAnnotation, animated: false)
                return
            }

            if let cluster = annotation as? MKClusterAnnotation {
                let region = MKCoordinateRegion(
                    center: cluster.coordinate,
                    latitudinalMeters: 500,
                    longitudinalMeters: 500
                )
                mapView.setRegion(region, animated: true)
                mapView.deselectAnnotation(cluster, animated: false)
            }
        }
    }
}
