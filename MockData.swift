import Foundation

struct MockData {
    static let standardUser = User(
        id: UUID(),
        username: "midnightmuse",
        displayName: "Mira Vale",
        email: "mira@example.com",
        avatarSystemName: "person.crop.circle.fill",
        isAnonymous: false,
        followers: 428,
        following: 192,
        streakWeeks: 6
    )

    static let anonymousUser = User(
        id: UUID(),
        username: "shadow",
        displayName: "",
        email: "",
        avatarSystemName: "theatermasks.fill",
        isAnonymous: true,
        followers: 0,
        following: 0,
        streakWeeks: 0
    )

    static let users: [User] = [
        standardUser,
        User(id: UUID(), username: "velvetnote", displayName: "Lena", email: "lena@example.com", avatarSystemName: "person.crop.circle", isAnonymous: false, followers: 932, following: 244, streakWeeks: 3),
        User(id: UUID(), username: "honeyhour", displayName: "Ari", email: "ari@example.com", avatarSystemName: "person.crop.circle.fill", isAnonymous: false, followers: 301, following: 118, streakWeeks: 8),
        anonymousUser
    ]

    static let reactions = [
        Reaction(id: UUID(), emoji: "🔥", count: 132, didReact: false),
        Reaction(id: UUID(), emoji: "🙈", count: 84, didReact: true),
        Reaction(id: UUID(), emoji: "😂", count: 51, didReact: false)
    ]

    static let posts: [Post] = {
        let linkedID = UUID()
        let first = Post(
            id: linkedID,
            author: users[1],
            title: "The candle had one job",
            body: "A softly lit evening, a playlist trying its absolute best, and a candle that decided drama was the main character.",
            rating: 4,
            mood: "Chaotic",
            wouldRepeat: "Absolutely",
            position: "Classic",
            duration: "30-60 min",
            location: "Home",
            privacy: .public,
            tags: ["cosy", "date-night"],
            reactions: reactions,
            comments: [Comment(id: UUID(), author: users[2], text: "This sounds cinematic.", postedAt: .now.addingTimeInterval(-1200))],
            linkedPostID: nil,
            hidesTitle: false,
            postedAt: .now.addingTimeInterval(-3600),
            isBookmarked: true,
            privateNote: PrivateNote(id: UUID(), postID: linkedID, text: "Ask about that playlist later.", updatedAt: .now),
            mutualReactions: 2
        )

        return [
            first,
            Post(id: UUID(), author: users[3], title: "Mystery guest, five-star confidence", body: "No names, no breadcrumbs, just a very composed exit and a review that deserves a tiny trophy.", rating: 5, mood: "Spicy", wouldRepeat: "Yes", position: "Dealer's choice", duration: "10-30 min", location: "Hotel", privacy: .anonymous, tags: ["anonymous", "city"], reactions: reactions, comments: [], linkedPostID: linkedID, hidesTitle: true, postedAt: .now.addingTimeInterval(-7200), isBookmarked: false, privateNote: nil, expiresAt: .now.addingTimeInterval(10_800), mutualReactions: 1),
            Post(id: UUID(), author: users[2], title: "Rain check became rain yes", body: "It was meant to be a quiet night in. The weather disagreed, the mood improved, and the review board is still deliberating.", rating: 4, mood: "Romantic", wouldRepeat: "Absolutely", position: "Cosy", duration: "30-60 min", location: "Home", privacy: .public, tags: ["rainy", "romantic"], reactions: reactions, comments: [], linkedPostID: nil, hidesTitle: true, postedAt: .now.addingTimeInterval(-10800), isBookmarked: false, privateNote: nil),
            Post(id: UUID(), author: users[1], title: "Brunch plans were optimistic", body: "A bold scheduling decision was made. Brunch survived, barely, and the group chat received a suspiciously vague apology.", rating: 3, mood: "Spontaneous", wouldRepeat: "Yes", position: "Experimental", duration: "Under 10 min", location: "Elsewhere", privacy: .public, tags: ["brunch", "oops"], reactions: reactions, comments: [], linkedPostID: nil, hidesTitle: false, postedAt: .now.addingTimeInterval(-16000), isBookmarked: true, privateNote: nil),
            Post(id: UUID(), author: users[2], title: "The sequel had better lighting", body: "A linked follow-up with improved ambience, stronger logistics, and a suspicious amount of confidence for a weeknight.", rating: 5, mood: "Tender", wouldRepeat: "Absolutely", position: "Classic", duration: "Marathon", location: "Hotel", privacy: .public, tags: ["follow-up", "wrapped"], reactions: reactions, comments: [], linkedPostID: linkedID, hidesTitle: false, postedAt: .now.addingTimeInterval(-26000), isBookmarked: false, privateNote: nil, duetOriginalID: linkedID, mutualReactions: 3)
        ]
    }()

    static let drafts = [
        Draft(id: UUID(), title: "Saved for when you're ready to confess", body: "Half a thought, fully dramatic.", updatedAt: .now.addingTimeInterval(-4000), step: 2)
    ]

    static let stats = ProfileStats(averageRating: 4.6, topPosition: "Classic", averageDuration: "30-60 min", topReaction: "🔥", linkedChains: 7, commonMood: "Romantic", totalPosts: 28, followersGrowth: 18)

    static let notifications = [
        ActivityNotification(icon: "flame.fill", title: "Lena reacted", detail: "🔥 on The candle had one job", date: .now.addingTimeInterval(-500)),
        ActivityNotification(icon: "text.bubble.fill", title: "New comment", detail: "This sounds cinematic.", date: .now.addingTimeInterval(-1400)),
        ActivityNotification(icon: "person.badge.plus", title: "New follower", detail: "honeyhour followed you", date: .now.addingTimeInterval(-3200))
    ]

    static let circles = [
        CircleRecord(id: UUID(), name: "Velvet Room", emoji: "🌙", members: Array(users.prefix(3)), posts: Array(posts.prefix(2))),
        CircleRecord(id: UUID(), name: "Close Friends", emoji: "💌", members: [standardUser, users[2]], posts: Array(posts.suffix(2)))
    ]

    static let dailyPrompts = [
        "Review your most unexpected location",
        "Rate your most forgettable experience",
        "Describe it in exactly five words",
        "Best use of a Tuesday?",
        "The moment that deserved better lighting",
        "A tiny disaster with excellent timing",
        "The review you would only tell a friend",
        "When the playlist did too much",
        "The soft launch nobody asked for",
        "A follow-up worth documenting"
    ]
}

