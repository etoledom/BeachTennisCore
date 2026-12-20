import XCTest
@testable import BeachTennisCore

final class DrawAvailableTests: XCTestCase {
    func testDecodesResponsesWithoutTheDrawStructureFlags() throws {
        let available = try JSONDecoder().decode(DrawAvailable.self, from: Data(#"{"isAvailable":true}"#.utf8))
        XCTAssertTrue(available.isAvailable)
        XCTAssertNil(available.hasKnockout)
        XCTAssertNil(available.hasGroups)
    }

    func testDecodesTheDrawStructureFlags() throws {
        let json = #"{"isAvailable":true,"hasKnockout":false,"hasGroups":true}"#
        let available = try JSONDecoder().decode(DrawAvailable.self, from: Data(json.utf8))
        XCTAssertEqual(available.hasKnockout, false)
        XCTAssertEqual(available.hasGroups, true)
    }
}
