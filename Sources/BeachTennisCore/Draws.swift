public struct DrawAvailable: Codable, Sendable {
    public let isAvailable: Bool
    /// Whether the event has a knock-out draw (`GET tournaments/:key/draw`). Nil when unknown.
    public let hasKnockout: Bool?
    /// Whether the event has a round-robin group stage (`GET tournaments/:key/draw/groups`).
    /// Nil when unknown.
    public let hasGroups: Bool?
    /// The genders that have a draw, and which ones each has. A gender missing here has no draw
    /// (e.g. a men-only event). Nil when unknown: then assume both genders, as before.
    public let genders: [GenderDraws]?
    /// A team event between nations (e.g. the World Cup): its draw is `GET
    /// tournaments/:key/draw/teams`, and `isAvailable` is false so apps that don't know team
    /// events hide the draw. `hasKnockout` and `hasGroups` tell the parts of its main draw.
    /// Nil or false for other events.
    public let isTeamEvent: Bool?

    public init(isAvailable: Bool, hasKnockout: Bool? = nil, hasGroups: Bool? = nil, genders: [GenderDraws]? = nil, isTeamEvent: Bool? = nil) {
        self.isAvailable = isAvailable
        self.hasKnockout = hasKnockout
        self.hasGroups = hasGroups
        self.genders = genders
        self.isTeamEvent = isTeamEvent
    }
}

/// The draws of one gender of an event.
public struct GenderDraws: Codable, Sendable, Equatable {
    /// "M" or "W", as the `gender` parameter of the draw requests.
    public let gender: String
    public let hasKnockout: Bool
    public let hasGroups: Bool

    public init(gender: String, hasKnockout: Bool, hasGroups: Bool) {
        self.gender = gender
        self.hasKnockout = hasKnockout
        self.hasGroups = hasGroups
    }
}

/// A group of a round-robin stage, e.g. "Group A".
public struct DrawGroup: Codable, Sendable {
    public let name: String
    /// Teams in ITF's ranking order, first place first.
    public let standings: [GroupStanding]
    /// Every match of the group once.
    public let matches: [DrawMatch]

    public init(name: String, standings: [GroupStanding], matches: [DrawMatch]) {
        self.name = name
        self.standings = standings
        self.matches = matches
    }
}

public struct GroupStanding: Codable, Sendable {
    public let players: [Player?]
    public let seeding: Int?
    public let matchesPlayed: Int
    public let matchesWon: Int
    public let setsWon: Int
    public let setsLost: Int
    public let gamesWon: Int
    public let gamesLost: Int

    public init(players: [Player?], seeding: Int?, matchesPlayed: Int, matchesWon: Int, setsWon: Int, setsLost: Int, gamesWon: Int, gamesLost: Int) {
        self.players = players
        self.seeding = seeding
        self.matchesPlayed = matchesPlayed
        self.matchesWon = matchesWon
        self.setsWon = setsWon
        self.setsLost = setsLost
        self.gamesWon = gamesWon
        self.gamesLost = gamesLost
    }
}

public struct DrawRound: Codable, Sendable {
    public let description: String
    public let number: Int
    public let matches: [DrawMatch]

    public init(description: String, number: Int, matches: [DrawMatch]) {
        self.description = description
        self.number = number
        self.matches = matches
    }
}

public enum MatchStatus: String, Codable, Sendable {
    case toBePlayed = "TP"
    case playedAndCompleted = "PC"
    case notPlayerd = "NP"
    case playedAndAbandoned = "PA"
    case unknown
}

public enum ResultStatus: String, Codable, Sendable {
    case walkOver = "WO"
    case bye = "BYE"
}

public struct DrawMatch: Codable, Sendable {
    public let matchId: Int
    public let teams: [DrawTeam]
    public let status: MatchStatus
    public let statusDisplay: String?
    public let resultDescription: String?
    public let resultStatus: ResultStatus?

    public init(matchId: Int, teams: [DrawTeam], status: MatchStatus, statusDisplay: String?, resultDescription: String?, resultStatus: ResultStatus?) {
        self.matchId = matchId
        self.teams = teams
        self.status = status
        self.statusDisplay = statusDisplay
        self.resultDescription = resultDescription
        self.resultStatus = resultStatus
    }
}

public enum DrawTeamStatus: String, Codable, Sendable {
    case bye
    case toBePlayed
    case winning
    case losing
    case playedAndAbandoned
    case unknown
}

public struct DrawTeam: Codable, Sendable {
    public let players: [Player?]
    public let scores: [DrawScore]
    public let status: DrawTeamStatus
    public let statusDisplay: String?
    public let seeding: Int?

    public init(players: [Player?], scores: [DrawScore], seeding: Int?, status: DrawTeamStatus, statusDisplay: String?) {
        self.players = players
        self.scores = scores
        self.status = status
        self.seeding = seeding
        self.statusDisplay = statusDisplay
    }
}

public struct DrawScore: Codable, Sendable {
    public let score: Int
    public let losingScore: Int?

    public init(score: Int, losingScore: Int?) {
        self.score = score
        self.losingScore = losingScore
    }
}
