import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var showLogin = false
    @State private var showSignup = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                // Gradient background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.vibrantPink.opacity(0.95),
                        Color.vibrantOrange.opacity(0.88)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                GeometricCardBackground(type: .red, variant: .disc)
                VStack(alignment: .leading, spacing: 20) {
                    AppHeader(title: "After\nHours", subtitle: "Private ratings. Public chaos. Clean receipts.")
                    Spacer()
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Enter quietly")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundStyle(.black.opacity(0.45))
                        Text("Review the night without making the app look like homework.")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .lineSpacing(-2)
                    }
                    VStack(spacing: 10) {
                        Button("Create Account") { showSignup = true }.primaryPill()
                        Button("Log In") { showLogin = true }.secondaryPill()
                        Button { app.enterAnonymousMode() } label: {
                            Label("Stay anonymous", systemImage: "theatermasks.fill")
                        }
                        .redPill()
                    }
                }
                .padding(24)
            }
            .navigationDestination(isPresented: $showLogin) { LoginView() }
            .navigationDestination(isPresented: $showSignup) { SignUpView() }
        }
    }
}

struct LoginView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        AuthForm(title: "Welcome\nBack", actionTitle: "Log In", action: app.enterStandardMode) {
            GeometricField(title: "Email", text: $email)
                .textInputAutocapitalization(.never)
            GeometricSecureField(title: "Password", text: $password)
        }
    }
}

struct SignUpView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var username = ""
    @State private var displayName = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        AuthForm(title: "Create\nProfile", actionTitle: "Create Account", action: app.enterStandardMode) {
            GeometricField(title: "Username", text: $username)
                .textInputAutocapitalization(.never)
            GeometricField(title: "Display name", text: $displayName)
            GeometricField(title: "Email", text: $email)
                .textInputAutocapitalization(.never)
            GeometricSecureField(title: "Password", text: $password)
        }
    }
}

struct AuthForm<Fields: View>: View {
    var title: String
    var actionTitle: String
    var action: () -> Void
    @ViewBuilder var fields: Fields

    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.vibrantBlue.opacity(0.88),
                    Color.vibrantPurple.opacity(0.88)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            GeometricCardBackground(type: .cream, variant: .donut)
            VStack(alignment: .leading, spacing: 18) {
                AppHeader(title: title, subtitle: "Keep it spare. Keep it honest.", trailingIcon: nil)
                fields
                Spacer()
                Button(actionTitle, action: action).primaryPill()
            }
            .padding(24)
        }
    }
}

struct MainTabShell: View {
    @EnvironmentObject private var app: AppViewModel
    @EnvironmentObject private var adManager: AdManager

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.15, green: 0.05, blue: 0.25),
                    Color(red: 0.12, green: 0.08, blue: 0.20)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            Group {
                switch app.selectedTab {
                case .home: HomeFeedView()
                case .explore: ExploreView()
                case .create: CreatePostView()
                case .activity: ActivityView()
                case .profile: ProfileView(user: app.currentUser)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 84)

            GlassTabBar(selection: $app.selectedTab)

            if adManager.isShowingAd { AdOverlayView() }
        }
    }
}

struct BottomTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        GlassTabBar(selection: $selection)
    }
}

struct HomeFeedView: View {
    @EnvironmentObject private var app: AppViewModel

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    AppHeader(title: "After\nHours", subtitle: "How was it? Be honest.")
                    HotRightNowStrip(posts: app.hotRightNow)
                    SwipeableCardStack(posts: $app.posts)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 34)
            }
        }
    }
}

struct PostDetailView: View {
    @EnvironmentObject private var app: AppViewModel
    var post: Post

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PostCard(post: post, compact: false, type: .red)
                Text(post.body)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .lineSpacing(3)
                detailGrid
                if let note = post.privateNote {
                    Label(note.text, systemImage: "lock.fill")
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .padding(14)
                        .background(Color.afterYellow.opacity(0.45), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                HStack(spacing: 10) {
                    Button("Write your side") { app.beginDuet(with: post) }.primaryPill()
                    ReactionPickerView(reactions: post.reactions, compact: true)
                }
                if let pair = app.duetPairs.first(where: { $0.original.id == post.id || $0.response.id == post.id }) {
                    LinkedPostChainView(posts: [], duetPair: pair)
                } else {
                    LinkedPostChainView(posts: app.posts.filter { $0.linkedPostID == post.id || $0.id == post.linkedPostID })
                }
                CommentsView(comments: post.comments)
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var detailGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            StatTile("Mood", post.mood)
            StatTile("Again", post.wouldRepeat)
            StatTile("Where", post.location)
            StatTile("Time", post.duration)
        }
    }
}

struct CreatePostView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var step = 1
    @State private var title = ""
    @State private var bodyText = ""
    @State private var hidesTitle = false
    @State private var rating = 3
    @State private var mood = "Romantic"
    @State private var repeatChoice = "Yes"
    @State private var position = ""
    @State private var duration = "10-30 min"
    @State private var location = "Home"
    @State private var privacy: PrivacySetting = .public
    @State private var tags = ""
    @State private var disappearsIn24Hours = false
    @State private var selectedCircleID: UUID?
    @State private var linkedPostID: UUID?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                AppHeader(title: "Spill\nThe Tea", subtitle: "Step \(step) of 4")
                ProgressView(value: Double(step), total: 4)
                    .tint(.afterPink)
                    .background(Color.afterInk.opacity(0.08), in: Capsule())
                currentStep
                HStack(spacing: 10) {
                    if step > 1 { Button("Back") { step -= 1 }.secondaryPill() }
                    Button(step == 4 ? "Post" : "Next") {
                        if step == 4 { publish() } else { step += 1 }
                    }
                    .primaryPill()
                }
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
    }

    @ViewBuilder private var currentStep: some View {
        switch step {
        case 1: storyStep
        case 2: rateStep
        case 3: detailsStep
        default: sharingStep
        }
    }

    private var storyStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            DailyPromptCard { title = $0 }
            if let duet = app.duetDraftOriginal {
                Label("Duet with \(duet.author.isAnonymous ? "a shadow" : duet.author.displayName)", systemImage: "link")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.afterPink, in: Capsule())
            }
            GeometricField(title: "Title", text: $title)
            GeometricField(title: "Body text / review", text: $bodyText, axis: .vertical)
                .lineLimit(5...8)
            Toggle("Hide title from readers", isOn: $hidesTitle)
                .font(.system(size: 15, weight: .black, design: .rounded))
                .tint(.afterPink)
        }
    }

    private var rateStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How was it?")
                .font(.system(size: 24, weight: .black, design: .rounded))
            RatingEmojiPicker(rating: $rating)
            MoodChipPicker(selection: $mood)
            Picker("Would I do it again?", selection: $repeatChoice) {
                Text("Yes").tag("Yes")
                Text("No").tag("No")
                Text("Absolutely").tag("Absolutely")
            }
            .pickerStyle(.segmented)
        }
    }

    private var detailsStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            GeometricField(title: "Most commonly used position", text: $position)
            Picker("Typical duration", selection: $duration) {
                ForEach(["Under 10 min", "10-30 min", "30-60 min", "Marathon"], id: \.self) { Text($0) }
            }
            .pickerStyle(.segmented)
            MoodChipPicker(moods: ["Home", "Hotel", "Elsewhere", "Outside", "Trip", "Party"], selection: $location)
            Picker("Link to older post", selection: $linkedPostID) {
                Text("No chain").tag(UUID?.none)
                ForEach(app.posts) { post in Text(post.title).tag(Optional(post.id)) }
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
        }
    }

    private var sharingStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Privacy", selection: $privacy) {
                ForEach(PrivacySetting.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.inline)
            .font(.system(size: 15, weight: .bold, design: .rounded))
            GeometricField(title: "Optional tags", text: $tags)
            Toggle("Disappears in 24 hours", isOn: $disappearsIn24Hours)
                .tint(.afterPink)
                .font(.system(size: 15, weight: .black, design: .rounded))
            Picker("Share to Circle", selection: $selectedCircleID) {
                Text("No Circle").tag(UUID?.none)
                ForEach(app.circles) { circle in Text("\(circle.emoji) \(circle.name)").tag(Optional(circle.id)) }
            }
            Text("Drafts stay saved for when you're ready to confess.")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(Color.afterMuted)
        }
    }

    private func publish() {
        let selectedCircle = app.circles.first { $0.id == selectedCircleID }
        let newPost = Post(
            id: UUID(),
            author: app.currentUser,
            title: title.isEmpty ? "Untitled confession" : title,
            body: bodyText.isEmpty ? "A short and suspiciously charming note." : bodyText,
            rating: rating,
            mood: mood,
            wouldRepeat: repeatChoice,
            position: position.isEmpty ? "Unspecified" : position,
            duration: duration,
            location: location,
            privacy: privacy,
            tags: tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
            reactions: MockData.reactions,
            comments: [],
            linkedPostID: linkedPostID,
            hidesTitle: hidesTitle,
            postedAt: .now,
            isBookmarked: false,
            privateNote: nil,
            expiresAt: disappearsIn24Hours ? Date().addingTimeInterval(86_400) : nil,
            circleID: selectedCircle?.id,
            circleName: selectedCircle?.name
        )
        app.addPost(newPost)
        resetForm()
    }

    private func resetForm() {
        step = 1
        title = ""
        bodyText = ""
        hidesTitle = false
        rating = 3
        mood = "Romantic"
        repeatChoice = "Yes"
        position = ""
        duration = "10-30 min"
        location = "Home"
        privacy = .public
        tags = ""
        disappearsIn24Hours = false
        selectedCircleID = nil
        linkedPostID = nil
    }
}

struct ExploreView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var selectedChip = "Trending"
    let chips = ["Trending", "Spicy", "Cosy", "New", "Chains", "Romantic", "This week"]

    var filteredPosts: [Post] {
        switch selectedChip {
        case "Spicy", "Cosy", "Romantic": app.posts.filter { $0.mood == selectedChip }
        case "Chains": app.posts.filter { $0.linkedPostID != nil || $0.isDuet }
        case "New": app.posts.sorted { $0.postedAt > $1.postedAt }
        default: app.posts.sorted { $0.reactionCount > $1.reactionCount }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    AppHeader(title: "The Best\nCategories", subtitle: "Browse by tag, mood, and mischief.")
                    MoodChipPicker(moods: chips, selection: $selectedChip)
                    ZStack(alignment: .topLeading) {
                        GeometricCardBackground(type: .cream, variant: .donut)
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(selectedChip)
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                Text("Posts")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.afterMuted)
                            }
                            Spacer()
                            Text("\(filteredPosts.count)")
                                .font(.system(size: 72, weight: .regular, design: .rounded))
                        }
                        .padding(22)
                    }
                    .frame(height: 260)
                    ForEach(Array(filteredPosts.enumerated()), id: \.element.id) { index, post in
                        NavigationLink { PostDetailView(post: post) } label: {
                            PostCard(post: post, compact: true, type: index.isMultiple(of: 2) ? .red : .cream)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            .background(Color.afterCream.ignoresSafeArea())
        }
    }
}

struct ActivityView: View {
    @EnvironmentObject private var app: AppViewModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                AppHeader(title: "Recent\nActivity", subtitle: "Reactions, follows, and comments.")
                ForEach(app.notifications) { notification in
                    HStack(spacing: 14) {
                        Image(systemName: notification.icon)
                            .font(.system(size: 18, weight: .black))
                            .frame(width: 48, height: 48)
                            .background(Color.afterPink, in: Circle())
                        VStack(alignment: .leading, spacing: 3) {
                            Text(notification.title)
                                .font(.system(size: 18, weight: .black, design: .rounded))
                            Text(notification.detail)
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.afterMuted)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
    }
}

struct ProfileView: View {
    @EnvironmentObject private var app: AppViewModel
    var user: User

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    AppHeader(title: user.isAnonymous ? "In The\nShadows" : user.displayName, subtitle: user.isAnonymous ? "Anonymous mode" : "@\(user.username)", trailingIcon: nil)
                    profileHero
                    quickStats
                    StreakBadge(weeks: user.streakWeeks)
                    navigationGrid
                    if !app.fadedPosts.isEmpty { FadedArchiveView(posts: app.fadedPosts) }
                    VibeWrappedCard(stats: app.stats)
                }
                .padding(20)
            }
            .toolbar { NavigationLink { SettingsView() } label: { Image(systemName: "gearshape.fill") } }
            .background(Color.afterCream.ignoresSafeArea())
        }
    }

    private var profileHero: some View {
        ZStack(alignment: .bottomLeading) {
            GeometricCardBackground(type: .black, variant: .split)
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(user.isAnonymous ? "Private" : "Public")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(Color.afterCream.opacity(0.58))
                    Text("\(app.stats.totalPosts)")
                        .font(.system(size: 78, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.afterCream)
                }
                Spacer()
                if user.isAnonymous {
                    AnonAvatarView(size: 72)
                } else {
                    Image(systemName: user.avatarSystemName)
                        .font(.system(size: 68, weight: .regular))
                        .foregroundStyle(Color.afterCream)
                }
            }
            .padding(22)
        }
        .frame(height: 300)
    }

    private var quickStats: some View {
        HStack(spacing: 8) {
            StatTile("Followers", "\(user.followers)")
            StatTile("Following", "\(user.following)")
            StatTile("Streak", "\(user.streakWeeks)w")
        }
    }

    private var navigationGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            NavigationLink("Stats", destination: StatsDashboardView(stats: app.stats)).redPill(compact: true)
            NavigationLink("Circles", destination: CirclesView()).secondaryPill()
            NavigationLink("Followers", destination: FollowersView()).secondaryPill()
            NavigationLink("Bookmarks", destination: BookmarksView()).secondaryPill()
            NavigationLink("Drafts", destination: DraftsView()).secondaryPill()
        }
    }
}

struct StatsDashboardView: View {
    var stats: ProfileStats

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                StatsScreen(stats: stats)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    StatTile("Average rating", String(format: "%.1f", stats.averageRating))
                    StatTile("Top position", stats.topPosition)
                    StatTile("Duration", stats.averageDuration)
                    StatTile("Top reaction", stats.topReaction)
                    StatTile("Chains", "\(stats.linkedChains)")
                    StatTile("Growth", "+\(stats.followersGrowth)")
                }
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
        .navigationTitle("Stats")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FollowersView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                AppHeader(title: "Followers", subtitle: "People around the room.", trailingIcon: nil)
                ForEach(MockData.users) { user in
                    HStack(spacing: 12) {
                        if user.isAnonymous { AnonAvatarView(size: 42) } else { Image(systemName: user.avatarSystemName).font(.system(size: 34)).frame(width: 42, height: 42) }
                        VStack(alignment: .leading) {
                            Text(user.isAnonymous ? "Shadow account" : user.displayName)
                                .font(.system(size: 17, weight: .black, design: .rounded))
                            Text(user.isAnonymous ? "Anonymous" : "@\(user.username)")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.afterMuted)
                        }
                        Spacer()
                        Button("Follow") { }.redPill(compact: true).frame(width: 96)
                    }
                    .padding(14)
                    .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
        .navigationTitle("Followers")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SettingsView: View {
    @EnvironmentObject private var preferences: RatingPreferences

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                AppHeader(title: "Settings", subtitle: "Taste, privacy, and account controls.", trailingIcon: nil)
                settingsBlock("Rating emoji") {
                    Picker("Rating emoji", selection: $preferences.selectedEmoji) {
                        ForEach(RatingEmoji.allCases) { emoji in Text("\(emoji.rawValue) \(emoji.label)").tag(emoji) }
                    }
                    .pickerStyle(.inline)
                }
                settingsBlock("Privacy") {
                    Toggle("Shake to Reveal Titles", isOn: $preferences.shakeToRevealTitles)
                    Toggle("Anonymous mode", isOn: $preferences.anonymousMode)
                }
                settingsBlock("Preferences") {
                    SettingsRow(icon: "person.crop.circle", title: "Edit profile")
                    SettingsRow(icon: "bell", title: "Notification preferences")
                    SettingsRow(icon: "paintpalette", title: "Accent colour")
                    SettingsRow(icon: "shield", title: "Content moderation and report tools")
                    SettingsRow(icon: "rectangle.portrait.and.arrow.right", title: "Log out")
                }
            }
            .padding(20)
        }
        .tint(.afterPink)
        .background(Color.afterCream.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func settingsBlock<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 20, weight: .black, design: .rounded))
            content()
                .font(.system(size: 15, weight: .bold, design: .rounded))
        }
        .padding(16)
        .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct SettingsRow: View {
    var icon: String
    var title: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).frame(width: 24)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 11, weight: .black))
        }
        .padding(.vertical, 7)
    }
}

struct BookmarksView: View {
    var body: some View {
        ArchiveListView(title: "Bookmarks", subtitle: "Saved stories.", posts: MockData.posts.filter(\.isBookmarked))
    }
}

struct DraftsView: View {
    @EnvironmentObject private var app: AppViewModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                AppHeader(title: "Drafts", subtitle: "Saved for later.", trailingIcon: nil)
                ForEach(app.drafts) { draft in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(draft.title)
                            .font(.system(size: 20, weight: .black, design: .rounded))
                        Text("Step \(draft.step) • \(draft.updatedAt.formatted(date: .omitted, time: .shortened))")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.afterMuted)
                        Text(draft.body)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
        .navigationTitle("Drafts")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ArchiveListView: View {
    var title: String
    var subtitle: String
    var posts: [Post]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                AppHeader(title: title, subtitle: subtitle, trailingIcon: nil)
                ForEach(Array(posts.enumerated()), id: \.element.id) { index, post in
                    NavigationLink { PostDetailView(post: post) } label: {
                        PostCard(post: post, compact: true, type: index.isMultiple(of: 2) ? .cream : .red)
                    }
                    .buttonStyle(.plain)
                }
                if posts.isEmpty {
                    Text("Nothing here yet.")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(Color.afterMuted)
                        .frame(maxWidth: .infinity, minHeight: 220)
                }
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FadedArchiveView: View {
    var posts: [Post]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Faded")
                .font(.system(size: 20, weight: .black, design: .rounded))
            ForEach(posts) { post in
                Text(post.title)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .opacity(0.58)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }
}

struct CommentsView: View {
    var comments: [Comment]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Comments")
                .font(.system(size: 20, weight: .black, design: .rounded))
            if comments.isEmpty {
                Text("No comments yet.")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.afterMuted)
            } else {
                ForEach(comments) { comment in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(comment.author.isAnonymous ? "Hidden" : comment.author.displayName)
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundStyle(Color.afterMuted)
                        Text(comment.text)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }
}

struct Header: View {
    var title: String
    var subtitle: String

    var body: some View {
        AppHeader(title: title, subtitle: subtitle, trailingIcon: nil)
    }
}

struct StatTile: View {
    var label: String
    var value: String

    init(_ label: String, _ value: String) {
        self.label = label
        self.value = value
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.62)
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Color.afterMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

#Preview("Onboarding") {
    OnboardingView()
        .environmentObject(AppViewModel())
        .environmentObject(RatingPreferences())
        .environmentObject(AdManager())
}

#Preview("Home") {
    MainTabShell()
        .environmentObject(AppViewModel())
        .environmentObject(RatingPreferences())
        .environmentObject(AdManager())
}
