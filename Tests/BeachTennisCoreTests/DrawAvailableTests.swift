import XCTest
@testable import BeachTennisCore

final class DrawAvailableTests: XCTestCase {
    func testDecodesResponsesWithoutTheDrawStructureFlags() throws {
        let available = try JSONDecoder().decode(DrawAvailable.self, from: Data(#"{"isAvailable":true}"#.utf8))
        XCTAssertTrue(available.isAvailable)
        XCTAssertNil(available.hasKnockout)
        XCTAssertNil(available.hasGroups)
        XCTAssertNil(available.genders)
    }

    func testDecodesTheGendersWithADraw() throws {
        let json = #"{"isAvailable":true,"genders":[{"gender":"M","hasKnockout":true,"hasGroups":false}]}"#
        let available = try JSONDecoder().decode(DrawAvailable.self, from: Data(json.utf8))
        XCTAssertEqual(available.genders, [GenderDraws(gender: "M", hasKnockout: true, hasGroups: false)])
    }

    func testDecodesTheDrawStructureFlags() throws {
        let json = #"{"isAvailable":true,"hasKnockout":false,"hasGroups":true}"#
        let available = try JSONDecoder().decode(DrawAvailable.self, from: Data(json.utf8))
        XCTAssertEqual(available.hasKnockout, false)
        XCTAssertEqual(available.hasGroups, true)
    }
}
