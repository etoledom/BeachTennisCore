import Foundation

/// What `GET /app/config?platform=ios|android` returns: the versions the app should be on.
///
/// Every field is optional: with nothing configured the app shows no notice.
public struct AppConfig: Codable, Sendable, Equatable {
    /// The newest release. Older apps show a notice they can dismiss.
    public let latestVersion: String?
    /// The oldest release that still works. Older apps must update before going on.
    public let minimumVersion: String?
    /// Where to update: the App Store or Play Store page.
    public let updateUrl: String?

    public init(latestVersion: String? = nil, minimumVersion: String? = nil, updateUrl: String? = nil) {
        self.latestVersion = latestVersion
        self.minimumVersion = minimumVersion
        self.updateUrl = updateUrl
    }

    public enum UpdateStatus: Equatable, Sendable {
        case upToDate
        /// A newer version exists; the app keeps working.
        case updateAvailable
        /// This version is below the minimum: the app must be updated.
        case updateRequired
    }

    /// How `currentVersion` (the app's `CFBundleShortVersionString`) compares with this config.
    /// A version that can't be read never asks for an update.
    public func updateStatus(currentVersion: String) -> UpdateStatus {
        guard let current = AppVersion(currentVersion) else {
            return .upToDate
        }
        if let minimum = minimumVersion.flatMap(AppVersion.init), current < minimum {
            return .updateRequired
        }
        if let latest = latestVersion.flatMap(AppVersion.init), current < latest {
            return .updateAvailable
        }
        return .upToDate
    }
}

/// A dotted version number such as "3.2" or "3.10.1". Missing parts count as 0, so "3.2" == "3.2.0".
public struct AppVersion: Comparable, Sendable, CustomStringConvertible {
    public let components: [Int]

    public init?(_ string: String) {
        let parts = string.trimmingCharacters(in: .whitespaces).split(separator: ".", omittingEmptySubsequences: false)
        guard !parts.isEmpty, parts.count <= 4 else {
            return nil
        }
        var components: [Int] = []
        for part in parts {
            guard !part.isEmpty, part.allSatisfy({ $0.isASCII && $0.isNumber }), let number = Int(part) else {
                return nil
            }
            components.append(number)
        }
        self.components = components
    }

    public var description: String {
        components.map(String.init).joined(separator: ".")
    }

    public static func == (lhs: AppVersion, rhs: AppVersion) -> Bool {
        compare(lhs, rhs) == 0
    }

    public static func < (lhs: AppVersion, rhs: AppVersion) -> Bool {
        compare(lhs, rhs) < 0
    }

    private static func compare(_ lhs: AppVersion, _ rhs: AppVersion) -> Int {
        let count = max(lhs.components.count, rhs.components.count)
        for index in 0 ..< count {
            let left = index < lhs.components.count ? lhs.components[index] : 0
            let right = index < rhs.components.count ? rhs.components[index] : 0
            if left != right {
                return left < right ? -1 : 1
            }
        }
        return 0
    }
}
