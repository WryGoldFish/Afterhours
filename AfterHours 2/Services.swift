import CloudKit
import Combine
import CoreData
import Foundation

@MainActor
final class AdManager: ObservableObject {
    @Published var isShowingAd = false
    @Published var didFinish = false

    func showRewardedAd(onAdComplete: @escaping () -> Void) {
        isShowingAd = true
        didFinish = false
        Task {
            try? await Task.sleep(for: .seconds(3))
            isShowingAd = false
            didFinish = true
            onAdComplete()
        }
    }
}

final class CloudKitService {
    static let shared = CloudKitService()

    let container: CKContainer
    let publicDatabase: CKDatabase
    let privateDatabase: CKDatabase

    lazy var persistentContainer: NSPersistentCloudKitContainer = {
        let container = NSPersistentCloudKitContainer(name: "AfterHours_2")
        let publicOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: Bundle.main.bundleIdentifier ?? "iCloud.AfterHours")
        publicOptions.databaseScope = .public
        container.persistentStoreDescriptions.first?.cloudKitContainerOptions = publicOptions
        return container
    }()

    private init(container: CKContainer = .default()) {
        self.container = container
        publicDatabase = container.publicCloudDatabase
        privateDatabase = container.privateCloudDatabase
    }

    func record(for user: User) -> CKRecord {
        let record = CKRecord(recordType: "User", recordID: CKRecord.ID(recordName: user.id.uuidString))
        record["username"] = user.username as CKRecordValue
        record["displayName"] = user.displayName as CKRecordValue
        record["isAnonymous"] = user.isAnonymous as CKRecordValue
        record["followers"] = user.followers as CKRecordValue
        record["following"] = user.following as CKRecordValue
        return record
    }

    func record(for post: Post) -> CKRecord {
        let record = CKRecord(recordType: "Post", recordID: CKRecord.ID(recordName: post.id.uuidString))
        record["authorID"] = post.author.id.uuidString as CKRecordValue
        record["title"] = post.title as CKRecordValue
        record["body"] = post.body as CKRecordValue
        record["rating"] = post.rating as CKRecordValue
        record["mood"] = post.mood as CKRecordValue
        record["privacy"] = post.privacy.rawValue as CKRecordValue
        record["hidesTitle"] = post.hidesTitle as CKRecordValue
        record["postedAt"] = post.postedAt as CKRecordValue
        record["linkedPostID"] = post.linkedPostID?.uuidString as CKRecordValue?
        record["expiresAt"] = post.expiresAt as CKRecordValue?
        record["duetOriginalID"] = post.duetOriginalID?.uuidString as CKRecordValue?
        record["circleID"] = post.circleID?.uuidString as CKRecordValue?
        record["circleName"] = post.circleName as CKRecordValue?
        record["mutualReactions"] = post.mutualReactions as CKRecordValue
        return record
    }

    func record(for reaction: Reaction, postID: UUID) -> CKRecord {
        let record = CKRecord(recordType: "Reaction", recordID: CKRecord.ID(recordName: reaction.id.uuidString))
        record["postID"] = postID.uuidString as CKRecordValue
        record["emoji"] = reaction.emoji as CKRecordValue
        record["count"] = reaction.count as CKRecordValue
        return record
    }

    func record(for comment: Comment, postID: UUID) -> CKRecord {
        let record = CKRecord(recordType: "Comment", recordID: CKRecord.ID(recordName: comment.id.uuidString))
        record["postID"] = postID.uuidString as CKRecordValue
        record["authorID"] = comment.author.id.uuidString as CKRecordValue
        record["text"] = comment.text as CKRecordValue
        record["postedAt"] = comment.postedAt as CKRecordValue
        return record
    }

    func record(for draft: Draft) -> CKRecord {
        let record = CKRecord(recordType: "Draft", recordID: CKRecord.ID(recordName: draft.id.uuidString))
        record["title"] = draft.title as CKRecordValue
        record["body"] = draft.body as CKRecordValue
        record["updatedAt"] = draft.updatedAt as CKRecordValue
        record["step"] = draft.step as CKRecordValue
        return record
    }

    func record(for circle: CircleRecord) -> CKRecord {
        let record = CKRecord(recordType: "CircleRecord", recordID: CKRecord.ID(recordName: circle.id.uuidString))
        record["name"] = circle.name as CKRecordValue
        record["emoji"] = circle.emoji as CKRecordValue
        record["memberIDs"] = circle.members.map { $0.id.uuidString } as CKRecordValue
        return record
    }

    func makeFeedSubscription() -> CKQuerySubscription {
        let predicate = NSPredicate(value: true)
        let subscription = CKQuerySubscription(recordType: "Post", predicate: predicate, subscriptionID: "feed-posts", options: [.firesOnRecordCreation, .firesOnRecordUpdate])
        let info = CKSubscription.NotificationInfo()
        info.shouldSendContentAvailable = true
        subscription.notificationInfo = info
        return subscription
    }

    func deleteExpiredPublicPost(_ post: Post) async {
        let recordID = CKRecord.ID(recordName: post.id.uuidString)
        _ = try? await publicDatabase.deleteRecord(withID: recordID)
    }
}

@MainActor
final class ExpiryManager {
    static let shared = ExpiryManager()
    private let cloudKit = CloudKitService.shared

    private init() { }

    func startForegroundCull(app: AppViewModel) {
        Task {
            app.cullExpiredPosts()
        }
    }

    func deleteExpiredPosts(_ posts: [Post]) async {
        for post in posts where post.privacy == .public || post.privacy == .anonymous {
            await cloudKit.deleteExpiredPublicPost(post)
        }
    }
}

final class StreakNotificationManager {
    static let shared = StreakNotificationManager()

    func scheduleSundayReminderIfNeeded(streakWeeks: Int) {
        guard streakWeeks > 0 else { return }
        // Hook UNUserNotificationCenter here once notification permission is requested.
    }
}

