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

    func testDecodesTheTeamEventFlag() throws {
        let old = try JSONDecoder().decode(DrawAvailable.self, from: Data(#"{"isAvailable":true}"#.utf8))
        XCTAssertNil(old.isTeamEvent)
        let json = #"{"isAvailable":false,"hasKnockout":true,"hasGroups":true,"isTeamEvent":true}"#
        let available = try JSONDecoder().decode(DrawAvailable.self, from: Data(json.utf8))
        XCTAssertEqual(available.isTeamEvent, true)
        XCTAssertFalse(available.isAvailable)
    }

    func testDecodesATeamDraw() throws {
        let json = #"""
        {"groups":[{"name":"Group A","standings":[{"nation":{"code":"ITA","countryCodeAlpha2":"IT","name":"Italy","flagUrl":"https://flagcdn.com/64x48/it.png"},"tiesPlayed":3,"tiesWon":3,"tiesLost":0}],
          "ties":[{"tieId":1,"sides":[{"nation":{"code":"ITA","countryCodeAlpha2":"IT","name":"Italy","flagUrl":""},"score":3,"status":"winning"},{"nation":null,"score":null,"status":"losing"}],"status":"PC"}]}],
         "knockout":[],"playoffs":[{"name":"Places 3–4","fromPlace":3,"toPlace":4,"rounds":[]}]}
        """#
        let draw = try JSONDecoder().decode(TeamDraw.self, from: Data(json.utf8))
        XCTAssertEqual(draw.groups[0].standings[0].nation.code, "ITA")
        XCTAssertEqual(draw.groups[0].ties[0].sides[0].score, 3)
        XCTAssertNil(draw.groups[0].ties[0].sides[1].nation)
        XCTAssertNil(draw.groups[0].ties[0].statusDisplay)
        XCTAssertEqual(draw.playoffs[0].fromPlace, 3)
    }
}
