import CloudKit
import Combine
import CoreData
import Foundation
import SwiftUI
import UIKit

struct User: Identifiable, Hashable {
    let id: UUID
    var username: String
    var displayName: String
    var email: String
    var avatarSystemName: String
    var isAnonymous: Bool
    var followers: Int
    var following: Int
    var streakWeeks: Int
}

struct Post: Identifiable, Hashable {
    let id: UUID
    var author: User
    var title: String
    var body: String
    var rating: Int
    var mood: String
    var wouldRepeat: String
    var position: String
    var duration: String
    var location: String
    var privacy: PrivacySetting
    var tags: [String]
    var reactions: [Reaction]
    var comments: [Comment]
    var linkedPostID: UUID?
    var hidesTitle: Bool
    var postedAt: Date
    var isBookmarked: Bool
    var privateNote: PrivateNote?
    var expiresAt: Date? = nil
    var isFaded: Bool = false
    var duetOriginalID: UUID? = nil
    var circleID: UUID? = nil
    var circleName: String? = nil
    var mutualReactions: Int = 0

    var isAnonymous: Bool { author.isAnonymous || privacy == .anonymous }
    var isExpired: Bool { expiresAt.map { $0 <= Date() } ?? false }
    var isDuet: Bool { duetOriginalID != nil }
    var reactionCount: Int { reactions.reduce(0) { $0 + $1.count } }
}

enum PrivacySetting: String, CaseIterable, Identifiable {
    case `public` = "Public"
    case followers = "Followers Only"
    case friends = "Friends Only"
    case anonymous = "Anonymous"

    var id: String { rawValue }
}

struct Rating: Identifiable, Hashable {
    let id = UUID()
    var value: Int
    var emoji: String
}

struct Reaction: Identifiable, Hashable {
    let id: UUID
    var emoji: String
    var count: Int
    var didReact: Bool
}

struct Comment: Identifiable, Hashable {
    let id: UUID
    var author: User
    var text: String
    var postedAt: Date
}

struct LinkedPost: Identifiable, Hashable {
    let id: UUID
    var postID: UUID
    var linkedPostID: UUID
    var note: String
}

struct ProfileStats: Hashable {
    var averageRating: Double
    var topPosition: String
    var averageDuration: String
    var topReaction: String
    var linkedChains: Int
    var commonMood: String
    var totalPosts: Int
    var followersGrowth: Int
}

struct AnonSession: Identifiable, Hashable {
    let id: UUID
    var createdAt: Date
    var maskSymbol: String
}

struct Draft: Identifiable, Hashable {
    let id: UUID
    var title: String
    var body: String
    var updatedAt: Date
    var step: Int
}

struct PrivateNote: Identifiable, Hashable {
    let id: UUID
    var postID: UUID
    var text: String
    var updatedAt: Date
}

struct DuetPair: Identifiable, Hashable {
    let id = UUID()
    var original: Post
    var response: Post
}

struct CircleRecord: Identifiable, Hashable {
    let id: UUID
    var name: String
    var emoji: String
    var members: [User]
    var posts: [Post]
}

struct DailyPrompt: Identifiable, Decodable, Hashable {
    let id: Int
    let text: String
}

enum RatingEmoji: String, CaseIterable, Identifiable {
    case eggplant = "🍆"
    case peach = "🍑"
    case chilli = "🌶️"
    case fire = "🔥"
    case star = "⭐"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .eggplant: "Eggplant"
        case .peach: "Peach"
        case .chilli: "Chilli"
        case .fire: "Fire"
        case .star: "Star"
        }
    }
}

@MainActor
final class RatingPreferences: ObservableObject {
    @Published var selectedEmoji: RatingEmoji {
        didSet { UserDefaults.standard.set(selectedEmoji.rawValue, forKey: Self.emojiKey) }
    }

    @Published var shakeToRevealTitles: Bool {
        didSet { UserDefaults.standard.set(shakeToRevealTitles, forKey: Self.shakeKey) }
    }

    @Published var anonymousMode: Bool {
        didSet { UserDefaults.standard.set(anonymousMode, forKey: Self.anonymousKey) }
    }

    private static let emojiKey = "ratingEmoji"
    private static let shakeKey = "shakeToRevealTitles"
    private static let anonymousKey = "anonymousMode"

    init() {
        let storedEmoji = UserDefaults.standard.string(forKey: Self.emojiKey) ?? RatingEmoji.eggplant.rawValue
        selectedEmoji = RatingEmoji(rawValue: storedEmoji) ?? .eggplant
        shakeToRevealTitles = UserDefaults.standard.object(forKey: Self.shakeKey) as? Bool ?? true
        anonymousMode = UserDefaults.standard.bool(forKey: Self.anonymousKey)
    }
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published var hasEnteredApp = false
    @Published var currentUser = MockData.standardUser
    @Published var posts = MockData.posts.shuffled()
    @Published var fadedPosts: [Post] = []
    @Published var drafts = MockData.drafts
    @Published var notifications = MockData.notifications
    @Published var circles = MockData.circles
    @Published var selectedTab: AppTab = .home
    @Published var showAd = false
    @Published var adMessage = "One quick moment..."
    @Published var duetDraftOriginal: Post?

    let stats = MockData.stats

    func enterAnonymousMode() {
        currentUser = MockData.anonymousUser
        hasEnteredApp = true
    }

    func enterStandardMode() {
        currentUser = MockData.standardUser
        hasEnteredApp = true
    }

    var hotRightNow: [Post] {
        posts
            .filter { $0.postedAt > Date().addingTimeInterval(-86_400) && !$0.isExpired }
            .sorted { $0.reactionCount > $1.reactionCount }
            .prefix(5)
            .map { $0 }
    }

    var duetPairs: [DuetPair] {
        posts.compactMap { response in
            guard let originalID = response.duetOriginalID,
                  let original = posts.first(where: { $0.id == originalID }) else { return nil }
            return DuetPair(original: original, response: response)
        }
    }

    func addPost(_ post: Post) {
        var newPost = post
        if let original = duetDraftOriginal {
            newPost.duetOriginalID = original.id
            newPost.linkedPostID = original.id
        }
        posts.insert(newPost, at: 0)
        duetDraftOriginal = nil
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        selectedTab = .home
    }

    func beginDuet(with post: Post) {
        duetDraftOriginal = post
        selectedTab = .create
    }

    func refreshForegroundData() {
        cullExpiredPosts()
    }

    func cullExpiredPosts() {
        let expired = posts.filter(\.isExpired).map { expiredPost -> Post in
            var faded = expiredPost
            faded.isFaded = true
            return faded
        }
        if !expired.isEmpty {
            fadedPosts.append(contentsOf: expired)
            posts.removeAll { $0.isExpired }
            Task { await ExpiryManager.shared.deleteExpiredPosts(expired) }
        }
    }
}


enum AppTab: CaseIterable {
    case home
    case explore
    case create
    case activity
    case profile

    var title: String {
        switch self {
        case .home: "Home"
        case .explore: "Explore"
        case .create: "Create"
        case .activity: "Activity"
        case .profile: "Profile"
        }
    }

    var icon: String {
        switch self {
        case .home: "house.fill"
        case .explore: "magnifyingglass"
        case .create: "plus"
        case .activity: "bell.fill"
        case .profile: "person.fill"
        }
    }
}

struct ActivityNotification: Identifiable, Hashable {
    let id = UUID()
    var icon: String
    var title: String
    var detail: String
    var date: Date
}
