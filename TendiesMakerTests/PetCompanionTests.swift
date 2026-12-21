import XCTest
import UIKit
@testable import TendiesMaker

final class PetCompanionTests: XCTestCase {
    func testEveryCompanionHasDecodableArtworkAndNewOnesHaveAlpha() throws {
        XCTAssertEqual(PetCompanion.allCases.count, 5)
        for companion in PetCompanion.allCases {
            let cg = try XCTUnwrap(companion.image?.cgImage, companion.rawValue)
            XCTAssertGreaterThan(cg.width, 100)
            XCTAssertNotEqual(cg.alphaInfo, .none)
            XCTAssertNotEqual(cg.alphaInfo, .noneSkipFirst)
            XCTAssertNotEqual(cg.alphaInfo, .noneSkipLast)
        }
    }

    func testPetSelectionAndBehaviorPersistWithLegacyDefaults() throws {
        let suite = "PocketForge.Pets.Tests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let original = AppSettings(defaults: defaults)
        XCTAssertEqual(original.petCharacter, "ghost")
        original.petCharacter = "joe"
        original.petClimb = false
        original.petSwing = false
        let restored = AppSettings(defaults: defaults)
        XCTAssertEqual(restored.petCharacter, "joe")
        XCTAssertFalse(restored.petClimb)
        XCTAssertFalse(restored.petSwing)
        defaults.set("removed-character", forKey: "petCharacter")
        XCTAssertEqual(AppSettings(defaults: defaults).petCharacter, "ghost")
    }

    func testFallingPetLandsOnCardButUpwardJumpPassesThrough() {
        let area = CGRect(x: 0, y: 0, width: 400, height: 800)
        let card = CGRect(x: 70, y: 300, width: 260, height: 100)
        var motion = PetExplorerMotion()
        motion.physics.position = CGPoint(x: 200, y: 269)
        motion.physics.velocity = CGVector(dx: 0, dy: 400)
        motion.step(dt: 1.0 / 30, area: area, halfSize: 30, platforms: [card],
                    gravity: CGVector(dx: 0, dy: 900), autonomous: false, climb: false, swing: false)
        XCTAssertEqual(motion.physics.position.y, 270, accuracy: 0.01)
        XCTAssertEqual(motion.physics.velocity.dy, 0)
        motion.release(velocity: CGVector(dx: 0, dy: -500))
        motion.step(dt: 1.0 / 30, area: area, halfSize: 30, platforms: [card],
                    gravity: CGVector(dx: 0, dy: 900), autonomous: false, climb: false, swing: false)
        XCTAssertLessThan(motion.physics.position.y, 270)
    }

    func testWallClimbSwingAndManualRelease() {
        let area = CGRect(x: 0, y: 0, width: 400, height: 800)
        var motion = PetExplorerMotion()
        motion.physics.position = CGPoint(x: 30, y: 400)
        motion.activityTime = 3
        func advance(_ motion: inout PetExplorerMotion) {
            motion.step(dt: 1.0 / 30, area: area, halfSize: 30, platforms: [],
                        gravity: CGVector(dx: 0, dy: 900), autonomous: true, climb: true, swing: true)
        }
        advance(&motion)
        XCTAssertEqual(motion.activity, .climbLeft)
        let y = motion.physics.position.y
        advance(&motion)
        XCTAssertLessThan(motion.physics.position.y, y)
        motion.activityTime = 2.5
        advance(&motion)
        XCTAssertEqual(motion.activity, .swing)
        motion.release(velocity: CGVector(dx: 100, dy: -200))
        XCTAssertEqual(motion.activity, .free)
        XCTAssertEqual(motion.physics.velocity.dx, 100)
    }

    func testExplorerRemainsInBoundsAcrossCardAndWallActions() {
        let area = CGRect(x: 8, y: 50, width: 375, height: 730)
        let cards = [CGRect(x: 30, y: 350, width: 160, height: 130),
                     CGRect(x: 210, y: 500, width: 150, height: 110)]
        var motion = PetExplorerMotion()
        motion.physics.position = CGPoint(x: 180, y: 150)
        for _ in 0..<7200 {
            motion.step(dt: 1.0 / 60, area: area, halfSize: 38, platforms: cards,
                        gravity: CGVector(dx: 130, dy: 900), autonomous: true, climb: true, swing: true)
            XCTAssertTrue(motion.physics.position.x.isFinite)
            XCTAssertTrue(motion.physics.position.y.isFinite)
            XCTAssertTrue((area.minX + 38...area.maxX - 38).contains(motion.physics.position.x))
            XCTAssertTrue((area.minY + 38...area.maxY - 38).contains(motion.physics.position.y))
        }
    }
}
