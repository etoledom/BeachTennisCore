import XCTest
@testable import BeachTennisCore

final class AppConfigTests: XCTestCase {
    func testVersionsCompareNumerically() {
        XCTAssertLessThan(AppVersion("3.9")!, AppVersion("3.10")!)
        XCTAssertLessThan(AppVersion("2.9.9")!, AppVersion("3")!)
        XCTAssertEqual(AppVersion("3.2")!, AppVersion("3.2.0")!)
        XCTAssertFalse(AppVersion("3.2.1")! < AppVersion("3.2")!)
    }

    func testInvalidVersionsAreRejected() {
        for invalid in ["", "3.", ".3", "3..1", "v3.1", "3.1-beta", "-1", "1.2.3.4.5", "３.1", "+3.1"] {
            XCTAssertNil(AppVersion(invalid), invalid)
        }
        XCTAssertEqual(AppVersion(" 3.1 ")?.description, "3.1")
    }

    func testUpdateStatus() {
        let config = AppConfig(latestVersion: "3.2.0", minimumVersion: "3.0", updateUrl: nil)
        XCTAssertEqual(config.updateStatus(currentVersion: "2.9.5"), .updateRequired)
        XCTAssertEqual(config.updateStatus(currentVersion: "3.0"), .updateAvailable)
        XCTAssertEqual(config.updateStatus(currentVersion: "3.1.9"), .updateAvailable)
        XCTAssertEqual(config.updateStatus(currentVersion: "3.2"), .upToDate)
        XCTAssertEqual(config.updateStatus(currentVersion: "3.3"), .upToDate)
    }

    func testNothingConfiguredOrUnreadableNeverAsksForAnUpdate() {
        XCTAssertEqual(AppConfig().updateStatus(currentVersion: "1.0"), .upToDate)
        let config = AppConfig(latestVersion: "garbage", minimumVersion: "also garbage")
        XCTAssertEqual(config.updateStatus(currentVersion: "1.0"), .upToDate)
        XCTAssertEqual(AppConfig(minimumVersion: "9.0").updateStatus(currentVersion: "unknown"), .upToDate)
    }

    func testDecodesMissingFields() throws {
        let config = try JSONDecoder().decode(AppConfig.self, from: Data(#"{"latestVersion":"3.2"}"#.utf8))
        XCTAssertEqual(config, AppConfig(latestVersion: "3.2"))
    }
}
