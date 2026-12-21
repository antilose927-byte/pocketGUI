import XCTest
@testable import TendiesMaker

final class PasscodeApplyResultTests: XCTestCase {
    private func completed() -> PasscodeThemeApplyResult {
        var result = PasscodeThemeApplyResult()
        result.keypadAttempted = true
        result.total = 10
        result.written = 10
        return result
    }

    func testCompleteKeypadApplicationAllowsAcknowledgement() {
        XCTAssertTrue(completed().keypadThemeAppliedSuccessfully)
    }

    func testPartialApplicationAndErrorsDoNotClaimSuccess() {
        var result = completed()
        result.written = 9
        XCTAssertFalse(result.keypadThemeAppliedSuccessfully)
        result = completed()
        result.failed = 1
        XCTAssertFalse(result.keypadThemeAppliedSuccessfully)
        result = completed()
        result.keypadError = "Permission denied"
        XCTAssertFalse(result.keypadThemeAppliedSuccessfully)
        result = completed()
        result.firstError = "Verification failed"
        XCTAssertFalse(result.keypadThemeAppliedSuccessfully)
    }

    func testEmptyAndWallpaperOnlyOperationsDoNotClaimKeypadSuccess() {
        XCTAssertFalse(PasscodeThemeApplyResult().keypadThemeAppliedSuccessfully)
        var result = completed()
        result.keypadAttempted = false
        XCTAssertFalse(result.keypadThemeAppliedSuccessfully)
        result = completed()
        result.total = 0
        result.written = 0
        XCTAssertFalse(result.keypadThemeAppliedSuccessfully)
    }
}
