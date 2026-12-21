import XCTest
import UIKit
@testable import TendiesMaker

final class StudioImageModeTests: XCTestCase {
    private func solidPhoto() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 120, height: 120), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 120, height: 120))
        }
    }

    private func cornerAlpha(_ data: Data) throws -> UInt8 {
        let image = try XCTUnwrap(UIImage(data: data)?.cgImage)
        var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let rendered = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: image.width, height: image.height,
                bitsPerComponent: 8, bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        XCTAssertTrue(rendered)
        return pixels[3]
    }

    func testPhotoModePreservesRectangularArtworkInEveryKey() throws {
        var snapshot = StudioSnapshot()
        snapshot.mode = .image
        snapshot.stretched = true
        snapshot.unclip = false
        snapshot.layers = [StudioImage(image: solidPhoto())]
        let keys = StudioRenderer.keyPNGs(snapshot, screen: CGSize(width: 1170, height: 2532))
        XCTAssertEqual(Set(keys.keys), Set(PasscodeKeypadLayout.keyOrder))
        for (digit, png) in keys {
            XCTAssertGreaterThan(try cornerAlpha(png), 250, "Photo-mode tile \(digit) must not be circle-masked")
        }
    }

    func testCircleModeKeepsRoundClippingAndOnlySelectedDigit() throws {
        var snapshot = StudioSnapshot()
        snapshot.mode = .circles
        snapshot.layers = [StudioImage(image: solidPhoto(), digit: "1")]
        let keys = StudioRenderer.keyPNGs(snapshot, screen: CGSize(width: 1170, height: 2532))
        XCTAssertEqual(Set(keys.keys), Set(["1"]))
        XCTAssertEqual(try cornerAlpha(XCTUnwrap(keys["1"])), 0)
    }

    func testArchiveKeepsPhotoTilesUnmodified() throws {
        var snapshot = StudioSnapshot()
        snapshot.mode = .image
        snapshot.stretched = true
        snapshot.layers = [StudioImage(image: solidPhoto())]
        let keys = StudioRenderer.keyPNGs(snapshot, screen: CGSize(width: 1170, height: 2532))
        let url = try StudioThemeArchive.export(keys, language: "ru", bold: false)
        defer { try? FileManager.default.removeItem(at: url) }
        let contents = ThemeZIP.read(try Data(contentsOf: url))
        let pngs = contents.filter { $0.key.hasSuffix(".png") }.map(\.value)
        XCTAssertFalse(pngs.isEmpty)
        for png in pngs { XCTAssertGreaterThan(try cornerAlpha(png), 250) }
    }
}
