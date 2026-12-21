import XCTest
@testable import TendiesMaker

final class StatusBarUnsupportedTests: XCTestCase {
    func testUnsupportedWifiSearchingIsRejectedBeforeSystemAccess() {
        for value in [true, false] {
            var settings = StatusBarSettings()
            settings.wifiSearching = value
            XCTAssertThrowsError(try StatusBarManager.shared.validated(settings)) { error in
                guard let status = error as? StatusBarError else {
                    return XCTFail("Expected StatusBarError, got \(error)")
                }
                switch status {
                case .unsupportedField(let field): XCTAssertEqual(field, "Поиск Wi-Fi")
                default: XCTFail("Expected explicit unsupported-field error, got \(error)")
                }
            }
        }
    }

    func testSupportedWifiAndCarrierSettingsRemainValid() {
        var settings = StatusBarSettings()
        settings.carrier = "PocketForge"
        settings.wifiBars = 3
        settings.wifiLinkWarning = false
        XCTAssertNoThrow(try StatusBarManager.shared.validated(settings))
    }
}
