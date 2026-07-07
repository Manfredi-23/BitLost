import SwiftUI
import MapKit
import CoreLocation

struct SwisstopoMapView: UIViewRepresentable {
    var blocks: [Block]
    var amenities: [AmenityPin]
    var selectedClimb: Climb?
    var focus: MapFocus?
    var layer: MapLayer
    var area: BoulderingArea
    var onBlockTapped: ((UUID) -> Void)?

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator

        mapView.register(BlockAnnotationView.self, forAnnotationViewWithReuseIdentifier: BlockAnnotationView.reuseIdentifier)
        mapView.register(ClusterAnnotationView.self, forAnnotationViewWithReuseIdentifier: ClusterAnnotationView.reuseIdentifier)
        mapView.register(AmenityAnnotationView.self, forAnnotationViewWithReuseIdentifier: AmenityAnnotationView.reuseIdentifier)

        context.coordinator.currentLayerId = layer.rawValue
        context.coordinator.currentAreaId = area.id
        context.coordinator.requestLocationPermission()
        mapView.showsUserLocation = true
        addTileOverlay(to: mapView, layerId: layer.rawValue)

        let region = MKCoordinateRegion(center: area.center, latitudinalMeters: area.span, longitudinalMeters: area.span)
        mapView.setRegion(region, animated: false)

        let boundaryRegion = MKCoordinateRegion(center: area.center, latitudinalMeters: area.cameraBoundary, longitudinalMeters: area.cameraBoundary)
        mapView.setCameraBoundary(MKMapView.CameraBoundary(coordinateRegion: boundaryRegion), animated: false)
        mapView.setCameraZoomRange(MKMapView.CameraZoomRange(minCenterCoordinateDistance: 50, maxCenterCoordinateDistance: 30000), animated: false)

        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {
        context.coordinator.onBlockTapped = onBlockTapped

        if context.coordinator.currentAreaId != area.id {
            context.coordinator.currentAreaId = area.id
            context.coordinator.savedRegion = nil
            context.coordinator.isShowingSelection = false
            let region = MKCoordinateRegion(center: area.center, latitudinalMeters: area.span, longitudinalMeters: area.span)
            uiView.setRegion(region, animated: true)
            let boundaryRegion = MKCoordinateRegion(center: area.center, latitudinalMeters: area.cameraBoundary, longitudinalMeters: area.cameraBoundary)
            uiView.setCameraBoundary(MKMapView.CameraBoundary(coordinateRegion: boundaryRegion), animated: false)
        }

        // Remember where the map was the moment a selection zooms in, so
        // dismissing the selection can fly back instead of stranding the user
        // at block-level zoom.
        let showingSelection = (selectedClimb != nil)
        if showingSelection && !context.coordinator.isShowingSelection {
            context.coordinator.savedRegion = uiView.region
        }
        context.coordinator.isShowingSelection = showingSelection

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
            var newAnnotations: [BlockAnnotation] = []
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
                annotation.hasFavorite = climbs.contains { $0.isFavorite }
                annotation.allSent = !climbs.isEmpty && climbs.allSatisfy { $0.isSent }
                newAnnotations.append(annotation)
            }
            uiView.addAnnotations(newAnnotations)
        }

        // Keep favorite / sent badges current even when the set of blocks is
        // unchanged (e.g. the user just favorited or logged a climb). The
        // block-id set stays the same in that case, so the rebuild above is
        // skipped and we refresh the existing pins in place instead.
        let blocksById = Dictionary(targetBlocks.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for case let blockAnnotation as BlockAnnotation in uiView.annotations {
            guard let id = blockAnnotation.blockId, let block = blocksById[id] else { continue }
            let hasFavorite = block.climbs.contains { $0.isFavorite }
            let allSent = !block.climbs.isEmpty && block.climbs.allSatisfy { $0.isSent }
            if blockAnnotation.hasFavorite != hasFavorite || blockAnnotation.allSent != allSent {
                blockAnnotation.hasFavorite = hasFavorite
                blockAnnotation.allSent = allSent
                (uiView.view(for: blockAnnotation) as? BlockAnnotationView)?.refresh()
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

        // One camera move per update, in priority order: a selected climb
        // zooms to its block; a fresh search-focus flies to the sector;
        // otherwise a dismissed selection restores the pre-zoom camera.
        if let selected = selectedClimb, let block = selected.block {
            let region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: block.latitude, longitude: block.longitude),
                latitudinalMeters: 500,
                longitudinalMeters: 500
            )
            uiView.setRegion(region, animated: true)
        } else if let focus, context.coordinator.lastFocusId != focus.id {
            context.coordinator.lastFocusId = focus.id
            context.coordinator.savedRegion = nil
            let region = MKCoordinateRegion(center: focus.center, latitudinalMeters: focus.span, longitudinalMeters: focus.span)
            uiView.setRegion(region, animated: true)
        } else if let saved = context.coordinator.savedRegion {
            context.coordinator.savedRegion = nil
            uiView.setRegion(saved, animated: true)
        }
    }

    private func addTileOverlay(to mapView: MKMapView, layerId: String) {
        let template = "https://wmts.geo.admin.ch/1.0.0/\(layerId)/default/current/3857/{z}/{x}/{y}.jpeg"
        let maxNativeZ = layerId == MapLayer.aerial.rawValue ? 20 : 17
        let overlay = OverzoomTileOverlay(urlTemplate: template, maxNativeZ: maxNativeZ)
        overlay.canReplaceMapContent = true
        overlay.minimumZ = 7
        mapView.addOverlay(overlay, level: .aboveLabels)
    }

    private class OverzoomTileOverlay: MKTileOverlay {
        let maxNativeZ: Int
        private let parentCache = NSCache<NSString, NSData>()

        init(urlTemplate: String?, maxNativeZ: Int) {
            self.maxNativeZ = maxNativeZ
            super.init(urlTemplate: urlTemplate)
            self.maximumZ = 22
            parentCache.countLimit = 64
        }

        override func url(forTilePath path: MKTileOverlayPath) -> URL {
            var adjustedPath = path
            if path.z > maxNativeZ {
                let diff = path.z - maxNativeZ
                adjustedPath = MKTileOverlayPath(
                    x: path.x >> diff,
                    y: path.y >> diff,
                    z: maxNativeZ,
                    contentScaleFactor: path.contentScaleFactor
                )
            }
            return super.url(forTilePath: adjustedPath)
        }

        override func loadTile(at path: MKTileOverlayPath, result: @escaping (Data?, Error?) -> Void) {
            guard path.z > maxNativeZ else {
                super.loadTile(at: path, result: result)
                return
            }

            let diff = path.z - maxNativeZ
            let parentPath = MKTileOverlayPath(
                x: path.x >> diff,
                y: path.y >> diff,
                z: maxNativeZ,
                contentScaleFactor: path.contentScaleFactor
            )
            let cacheKey = "\(parentPath.z)/\(parentPath.x)/\(parentPath.y)@\(parentPath.contentScaleFactor)" as NSString

            if let cached = parentCache.object(forKey: cacheKey) {
                let cropped = self.cropTile(from: cached as Data, path: path, diff: diff)
                result(cropped, nil)
                return
            }

            super.loadTile(at: parentPath) { [weak self] data, error in
                guard let self, let data, error == nil else {
                    result(nil, error)
                    return
                }
                self.parentCache.setObject(data as NSData, forKey: cacheKey)
                let cropped = self.cropTile(from: data, path: path, diff: diff)
                result(cropped, nil)
            }
        }

        private func cropTile(from parentData: Data, path: MKTileOverlayPath, diff: Int) -> Data? {
            guard let parentImage = UIImage(data: parentData)?.cgImage else { return parentData }

            let parentPixelW = CGFloat(parentImage.width)
            let parentPixelH = CGFloat(parentImage.height)
            let divisions = CGFloat(1 << diff)                       // 2^diff sub-tiles per axis

            let localX = CGFloat(path.x & ((1 << diff) - 1))        // offset within parent
            let localY = CGFloat(path.y & ((1 << diff) - 1))

            let cropW = parentPixelW / divisions
            let cropH = parentPixelH / divisions
            let cropRect = CGRect(
                x: localX * cropW,
                y: localY * cropH,
                width: cropW,
                height: cropH
            )

            guard let croppedCG = parentImage.cropping(to: cropRect) else { return parentData }

            // Scale up to full tile size
            let tileSize = CGSize(width: parentPixelW, height: parentPixelH)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let renderer = UIGraphicsImageRenderer(size: tileSize, format: format)
            let jpegData = renderer.jpegData(withCompressionQuality: 0.8) { ctx in
                UIImage(cgImage: croppedCG).draw(in: CGRect(origin: .zero, size: tileSize))
            }
            return jpegData
        }
    }

    class Coordinator: NSObject, MKMapViewDelegate, CLLocationManagerDelegate {
        var currentLayerId: String = MapLayer.base.rawValue
        var currentAreaId: String = ""
        var lastFocusId: UUID?
        /// Camera region captured before a selection zoom, restored on dismiss.
        var savedRegion: MKCoordinateRegion?
        var isShowingSelection = false
        var onBlockTapped: ((UUID) -> Void)?
        private let locationManager = CLLocationManager()

        override init() {
            super.init()
            locationManager.delegate = self
        }

        func requestLocationPermission() {
            if locationManager.authorizationStatus == .notDetermined {
                locationManager.requestWhenInUseAuthorization()
            }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let tileOverlay = overlay as? MKTileOverlay {
                return MKTileOverlayRenderer(tileOverlay: tileOverlay)
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }

            if let blockAnnotation = annotation as? BlockAnnotation {
                return mapView.dequeueReusableAnnotationView(withIdentifier: BlockAnnotationView.reuseIdentifier, for: blockAnnotation) as? BlockAnnotationView
            }

            if let amenityAnnotation = annotation as? AmenityAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: AmenityAnnotationView.reuseIdentifier, for: amenityAnnotation) as? AmenityAnnotationView
                view?.configure(for: amenityAnnotation.amenityType)
                return view
            }

            if let cluster = annotation as? MKClusterAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: ClusterAnnotationView.reuseIdentifier, for: cluster) as? ClusterAnnotationView
                return view
            }

            return nil
        }

        func mapView(_ mapView: MKMapView, clusterAnnotationForMemberAnnotations memberAnnotations: [MKAnnotation]) -> MKClusterAnnotation {
            MKClusterAnnotation(memberAnnotations: memberAnnotations)
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            for annotation in mapView.annotations {
                guard let view = mapView.view(for: annotation) as? BlockAnnotationView else { continue }
                view.clusteringIdentifier = "block-cluster"
            }
        }

        func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
            if let blockAnnotation = annotation as? BlockAnnotation, let blockId = blockAnnotation.blockId {
                onBlockTapped?(blockId)
                mapView.deselectAnnotation(blockAnnotation, animated: false)
                return
            }

            if let cluster = annotation as? MKClusterAnnotation {
                mapView.deselectAnnotation(cluster, animated: false)

                // Zoom to fit all of the cluster's members so one tap always
                // breaks the cluster apart, instead of a fixed zoom that may
                // leave tightly-packed pins still clustered.
                let memberRect = cluster.memberAnnotations.reduce(MKMapRect.null) { rect, member in
                    let point = MKMapPoint(member.coordinate)
                    return rect.union(MKMapRect(x: point.x, y: point.y, width: 0, height: 0))
                }
                guard !memberRect.isNull else { return }

                // Fit the members' bounding box exactly; the point-based edge
                // padding keeps pins off the screen edge while still zooming in
                // far enough to separate them. The map's camera zoom range caps
                // how close this can get for very tightly-packed clusters.
                let edgePadding = UIEdgeInsets(top: 100, left: 80, bottom: 100, right: 80)
                mapView.setVisibleMapRect(memberRect, edgePadding: edgePadding, animated: true)
            }
        }
    }
}
