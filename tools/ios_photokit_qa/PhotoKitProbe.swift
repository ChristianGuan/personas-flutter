import UIKit
import Photos

@main
@MainActor
final class ProbeApp: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        return true
    }
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "QA", sessionRole: session.role)
        config.delegateClass = ProbeScene.self
        return config
    }
    func changes(_ body: @escaping () -> Void) async throws {
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges(body) { ok, error in
                if ok { c.resume() } else { c.resume(throwing: error ?? photoError("PhotoKit change failed")) }
            }
        }
    }
    func stage(_ name: String) {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? name.write(to: folder.appendingPathComponent("stage.txt"), atomically: true, encoding: .utf8)
        NSLog("Halladin QA stage: %@", name)
    }
    func probe() async {
        stage("probe launched")
        var report: [String: Any] = ["scope": "actual PhotoStore on isolated iOS simulator, synthetic images only"]
        do {
            let store = try PhotoStore()
            if CommandLine.arguments.contains("--denied") {
                guard store.access == "none", (store.catalog()["albums"] as? [Any])?.isEmpty == true else { throw photoError("Denied access leaked a catalog") }
                var deniedRejected = false
                do { _ = try store.albumPhotos("unavailable") } catch { deniedRejected = true }
                guard deniedRejected else { throw photoError("Denied album did not fail") }
                report["deniedAccess"] = true
            } else {
                guard store.access == "full" else { throw photoError("Full test permission required") }
                let format = UIGraphicsImageRendererFormat(); format.scale = 1
                let image = UIGraphicsImageRenderer(size: CGSize(width: 32, height: 24), format: format).image { c in UIColor.blue.setFill(); c.fill(CGRect(x: 0, y: 0, width: 32, height: 24)) }
                let start = 1767225600.0, end = 1767312000.0
                var albumID = "", ids = [String]()
                stage("creating album")
                try await changes {
                    albumID = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: "Halladin QA synthetic").placeholderForCreatedAssetCollection.localIdentifier
                }
                stage("creating assets")
                try await changes {
                    for date in [start - 1, start, end - 1, end] {
                        let request = PHAssetChangeRequest.creationRequestForAsset(from: image)
                        request.creationDate = Date(timeIntervalSince1970: date)
                        ids.append(request.placeholderForCreatedAsset!.localIdentifier)
                    }
                }
                guard let album = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [albumID], options: nil).firstObject else { throw photoError("Synthetic album missing") }
                stage("adding assets to album")
                try await changes { PHAssetCollectionChangeRequest(for: album)?.addAssets(PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil)) }
                stage("querying native PhotoStore")
                let full = try store.albumPhotos(albumID)
                let filtered = try store.albumPhotos(albumID, fromMs: start * 1000, untilMs: end * 1000)
                guard full.count == 4, Set(filtered) == Set(["ph:" + ids[1], "ph:" + ids[2]]) else { throw photoError("PhotoKit date boundaries differ") }
                guard try store.albumPhotos(albumID, fromMs: (end+1)*1000, untilMs: (end+2)*1000).isEmpty else { throw photoError("Empty period not empty") }
                guard try store.albumPhotos(albumID).count == 4 else { throw photoError("Full album not restored") }
                let png = image.pngData()!
                let pixels = try PhotoStore.decode(png, edge: 100)
                guard pixels.width == 32, pixels.height == 24 else { throw photoError("No-EXIF decode failed") }
                var corruptRejected = false
                do { _ = try PhotoStore.decode(Data([1,2,3,4]), edge: 100) } catch { corruptRejected = true }
                guard corruptRejected else { throw photoError("Corrupt file accepted") }
                report.merge(["photos": 4, "filtered": 2, "inclusiveStartExclusiveEnd": true, "emptyRange": true, "fullAlbumRestored": true, "noExifDecode": true, "corruptRejected": true, "cleanup": "host removes exclusively created simulator"]) { _, b in b }
            }
            report["passed"] = true
        } catch { report["passed"] = false; report["error"] = error.localizedDescription }
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        stage("writing report")
        let suffix = CommandLine.arguments.contains("--denied") ? "denied" : "full"
        try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]).write(to: folder.appendingPathComponent("photokit-\(suffix).json"), options: .atomic)
    }
}

@MainActor
final class ProbeScene: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        let controller = UIViewController(); controller.view.backgroundColor = .white
        window.rootViewController = controller; window.makeKeyAndVisible(); self.window = window
        Task { await (UIApplication.shared.delegate as! ProbeApp).probe() }
    }
}
