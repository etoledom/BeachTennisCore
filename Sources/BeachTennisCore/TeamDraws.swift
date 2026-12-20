/// The draw of a team event between nations (e.g. the World Cup), `GET tournaments/:key/draw/teams`.
/// Nations meet in ties; each tie is a few matches between pairs of the two nations
/// (`GET tournaments/:key/draw/ties/:tieId`), and the nation that wins most of them wins the tie.
public struct TeamDraw: Codable, Sendable {
    /// The group stage. Empty when the event has none or it isn't out yet.
    public let groups: [TeamGroup]
    /// The main knock-out, first round first. Empty when the event has none or it isn't out yet.
    public let knockout: [TeamRound]
    /// The play-offs for the other places (3rd–4th, 5th–8th...), highest places first.
    public let playoffs: [TeamPlayoff]

    public init(groups: [TeamGroup], knockout: [TeamRound], playoffs: [TeamPlayoff]) {
        self.groups = groups
        self.knockout = knockout
        self.playoffs = playoffs
    }
}

/// A group of nations, e.g. "Group A".
public struct TeamGroup: Codable, Sendable {
    public let name: String
    /// In ITF's ranking order, first place first.
    public let standings: [NationStanding]
    /// Every tie of the group once.
    public let ties: [DrawTie]

    public init(name: String, standings: [NationStanding], ties: [DrawTie]) {
        self.name = name
        self.standings = standings
        self.ties = ties
    }
}

public struct NationStanding: Codable, Sendable {
    public let nation: Nation
    public let tiesPlayed: Int
    public let tiesWon: Int
    public let tiesLost: Int

    public init(nation: Nation, tiesPlayed: Int, tiesWon: Int, tiesLost: Int) {
        self.nation = nation
        self.tiesPlayed = tiesPlayed
        self.tiesWon = tiesWon
        self.tiesLost = tiesLost
    }
}

public struct TeamRound: Codable, Sendable {
    /// e.g. "Semi-finals", in the request's language.
    public let description: String
    public let number: Int
    public let ties: [DrawTie]

    public init(description: String, number: Int, ties: [DrawTie]) {
        self.description = description
        self.number = number
        self.ties = ties
    }
}

/// A knock-out for some of the places, e.g. "Places 5–8".
public struct TeamPlayoff: Codable, Sendable {
    /// In the request's language.
    public let name: String
    /// The best place it decides, e.g. 5 for "Places 5–8". Nil when unknown.
    public let fromPlace: Int?
    /// The worst place it decides. Nil when unknown.
    public let toPlace: Int?
    public let rounds: [TeamRound]

    public init(name: String, fromPlace: Int?, toPlace: Int?, rounds: [TeamRound]) {
        self.name = name
        self.fromPlace = fromPlace
        self.toPlace = toPlace
        self.rounds = rounds
    }
}

/// A meeting of two nations.
public struct DrawTie: Codable, Sendable {
    public let tieId: Int
    /// Always two. ITF's side 1 first.
    public let sides: [TieSide]
    public let status: MatchStatus
    /// e.g. "TO BE PLAYED", in the request's language. Nil when the score says it all.
    public let statusDisplay: String?

    public init(tieId: Int, sides: [TieSide], status: MatchStatus, statusDisplay: String?) {
        self.tieId = tieId
        self.sides = sides
        self.status = status
        self.statusDisplay = statusDisplay
    }
}

public struct TieSide: Codable, Sendable {
    /// Nil while it isn't known yet (a knock-out tie waiting for an earlier one).
    public let nation: Nation?
    public let seeding: Int?
    /// Matches won in the tie. Nil before it starts.
    public let score: Int?
    /// `.winning` or `.losing` once the tie is decided.
    public let status: DrawTeamStatus

    public init(nation: Nation?, seeding: Int?, score: Int?, status: DrawTeamStatus) {
        self.nation = nation
        self.seeding = seeding
        self.score = score
        self.status = status
    }
}

public struct Nation: Codable, Sendable, Equatable {
    /// ITF's three-letter code, e.g. "ESP" (as `Player.nationality`).
    public let code: String
    /// e.g. "ES". Empty when unknown.
    public let countryCodeAlpha2: String
    /// In the request's language.
    public let name: String
    public let flagUrl: String

    public init(code: String, countryCodeAlpha2: String, name: String, flagUrl: String) {
        self.code = code
        self.countryCodeAlpha2 = countryCodeAlpha2
        self.name = name
        self.flagUrl = flagUrl
    }
}
