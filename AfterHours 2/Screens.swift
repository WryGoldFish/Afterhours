import SwiftUI

// MARK: - Onboarding

struct OnboardingView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var showLogin = false
    @State private var showSignup = false
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                AnimatedMeshBackground(colors: [.vibrantPink, .vibrantOrange, .vibrantPurple])
                    .ignoresSafeArea()
                GeometricCardBackground(type: .red, variant: .disc)
                VStack(alignment: .leading, spacing: 20) {
                    AppHeader(title: "After\nHours", subtitle: "Private ratings. Public chaos. Clean receipts.")
                        .offset(y: appeared ? 0 : -30)
                        .opacity(appeared ? 1 : 0)
                    Spacer()
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Enter quietly")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundStyle(.black.opacity(0.45))
                        Text("Review the night without making the app look like homework.")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .lineSpacing(-2)
                    }
                    .foregroundStyle(.black)
                    .offset(y: appeared ? 0 : 40)
                    .opacity(appeared ? 1 : 0)
                    VStack(spacing: 10) {
                        Button("Create Account") { showSignup = true }.primaryPill()
                        Button("Log In") { showLogin = true }.secondaryPill()
                        Button { app.enterAnonymousMode() } label: {
                            Label("Stay anonymous", systemImage: "theatermasks.fill")
                        }.redPill()
                    }
                    .offset(y: appeared ? 0 : 60)
                    .opacity(appeared ? 1 : 0)
                }
                .padding(24)
            }
            .onAppear {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.72).delay(0.1)) {
                    appeared = true
                }
            }
            .navigationDestination(isPresented: $showLogin) { LoginView() }
            .navigationDestination(isPresented: $showSignup) { SignUpView() }
        }
    }
}

// MARK: - Animated Mesh Background

struct AnimatedMeshBackground: View {
    var colors: [Color]

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.016)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let c0 = colors[0]
                let c1 = colors.count > 1 ? colors[1] : colors[0]
                let c2 = colors.count > 2 ? colors[2] : colors[0]
                let blobs: [(CGPoint, CGFloat, Color)] = [
                    (CGPoint(x: size.width * (0.3 + 0.18 * sin(t * 0.4)),
                             y: size.height * (0.25 + 0.12 * cos(t * 0.3))),
                     size.width * 0.55, c0.opacity(0.85)),
                    (CGPoint(x: size.width * (0.7 + 0.14 * cos(t * 0.35)),
                             y: size.height * (0.55 + 0.15 * sin(t * 0.28))),
                     size.width * 0.5, c1.opacity(0.75)),
                    (CGPoint(x: size.width * (0.5 + 0.12 * sin(t * 0.5 + 1)),
                             y: size.height * (0.75 + 0.1 * cos(t * 0.42))),
                     size.width * 0.45, c2.opacity(0.65))
                ]
                ctx.addFilter(.blur(radius: 60))
                for (center, radius, color) in blobs {
                    let rect = CGRect(x: center.x - radius, y: center.y - radius,
                                     width: radius * 2, height: radius * 2)
                    ctx.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
        }
        .background(Color(red: 0.08, green: 0.04, blue: 0.14))
    }
}

// MARK: - Auth

struct LoginView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        AuthForm(title: "Welcome\nBack", actionTitle: "Log In", action: app.enterStandardMode) {
            GeometricField(title: "Email", text: $email).textInputAutocapitalization(.never)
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
            GeometricField(title: "Username", text: $username).textInputAutocapitalization(.never)
            GeometricField(title: "Display name", text: $displayName)
            GeometricField(title: "Email", text: $email).textInputAutocapitalization(.never)
            GeometricSecureField(title: "Password", text: $password)
        }
    }
}

struct AuthForm<Fields: View>: View {
    var title: String
    var actionTitle: String
    var action: () -> Void
    @ViewBuilder var fields: Fields
    @State private var appeared = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            AnimatedMeshBackground(colors: [Color(red: 0.06, green: 0.05, blue: 0.12), .vibrantPurple, .vibrantBlue])
                .ignoresSafeArea()
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.25), radius: 16, x: 0, y: 8)
            VStack(alignment: .leading, spacing: 18) {
                AppHeader(title: title, subtitle: "Keep it spare. Keep it honest.", trailingIcon: nil)
                    .offset(y: appeared ? 0 : -20)
                    .opacity(appeared ? 1 : 0)
                VStack(spacing: 12) { fields }
                    .padding(14)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .offset(y: appeared ? 0 : 30)
                    .opacity(appeared ? 1 : 0)
                Spacer()
                Button(actionTitle, action: action).primaryPill()
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)
            }
            .foregroundStyle(Color.afterCream)
            .padding(24)
        }
        .onAppear {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.75).delay(0.05)) {
                appeared = true
            }
        }
    }
}

// MARK: - Main Tab Shell

struct MainTabShell: View {
    @EnvironmentObject private var app: AppViewModel
    @EnvironmentObject private var adManager: AdManager

    var body: some View {
        ZStack(alignment: .bottom) {
            AnimatedMeshBackground(colors: [
                Color(red: 0.10, green: 0.04, blue: 0.22),
                Color(red: 0.08, green: 0.06, blue: 0.18),
                Color(red: 0.15, green: 0.05, blue: 0.28)
            ])
            .ignoresSafeArea()

            tabContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 88)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.97)),
                    removal: .opacity.combined(with: .scale(scale: 1.02))
                ))
                .id(app.selectedTab)
                .animation(.spring(response: 0.38, dampingFraction: 0.82), value: app.selectedTab)

            GlassTabBar(selection: $app.selectedTab)

            if adManager.isShowingAd {
                AdOverlayView()
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    .animation(.spring(response: 0.35, dampingFraction: 0.72), value: adManager.isShowingAd)
            }
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch app.selectedTab {
        case .home:     HomeFeedView()
        case .explore:  ExploreView()
        case .create:   CreatePostView()
        case .activity: ActivityView()
        case .profile:  ProfileView(user: app.currentUser)
        }
    }
}

struct BottomTabBar: View {
    @Binding var selection: AppTab
    var body: some View { GlassTabBar(selection: $selection) }
}

// MARK: - Home Feed

struct HomeFeedView: View {
    @EnvironmentObject private var app: AppViewModel
    @EnvironmentObject private var adManager: AdManager
    @State private var appeared = false

    private let cardTypes: [GraphicCardType] = [.vibrantPink, .vibrantPurple, .vibrantBlue, .vibrantTeal, .vibrantOrange, .red, .cream]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    AppHeader(title: "After\nHours", subtitle: "How was it? Be honest.")
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : -16)

                    HotRightNowStrip(posts: app.hotRightNow)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                    SwipeableCardStack(posts: $app.posts)
                        .opacity(appeared ? 1 : 0)
                        .scaleEffect(appeared ? 1 : 0.95)

                    feedCards
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 34)
            }
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
                    appeared = true
                }
            }
        }
    }

    private var feedCards: some View {
        let posts = Array(app.posts.dropFirst(5).prefix(10).enumerated())
        return VStack(spacing: 14) {
            ForEach(posts, id: \.element.id) { index, post in
                NavigationLink(destination: PostDetailView(post: post)) {
                    PostCard(post: post, compact: false, type: cardTypes[index % cardTypes.count])
                        .frame(minHeight: 200)
                }
                .buttonStyle(.plain)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 24)
                .animation(
                    .spring(response: 0.55, dampingFraction: 0.78).delay(Double(index) * 0.06),
                    value: appeared
                )
            }
        }
    }
}

// MARK: - Post Detail

struct PostDetailView: View {
    @EnvironmentObject private var app: AppViewModel
    var post: Post
    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                PostCard(post: post, compact: false, type: .red)
                    .frame(minHeight: 220)
                    .scaleEffect(appeared ? 1 : 0.96)
                    .opacity(appeared ? 1 : 0)

                Text(post.body)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .lineSpacing(3)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)

                detailGrid
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)

                if let note = post.privateNote {
                    Label(note.text, systemImage: "lock.fill")
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .padding(14)
                        .background(
                            Color.afterYellow.opacity(0.35),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(.white.opacity(0.15), lineWidth: 1)
                        )
                }

                HStack(spacing: 10) {
                    Button("Write your side") { app.beginDuet(with: post) }.primaryPill()
                    ReactionPickerView(reactions: post.reactions, compact: true)
                }

                duetOrLinkedView

                CommentsView(comments: post.comments)
            }
            .padding(20)
        }
        .background(
            AnimatedMeshBackground(colors: [
                Color(red: 0.06, green: 0.04, blue: 0.12),
                Color(red: 0.10, green: 0.06, blue: 0.18)
            ])
            .ignoresSafeArea()
        )
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) { appeared = true }
        }
    }

    private var detailGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            StatTile("Mood", post.mood)
            StatTile("Again", post.wouldRepeat)
            StatTile("Where", post.location)
            StatTile("Time", post.duration)
        }
    }

    private var duetOrLinkedView: some View {
        Group {
            if let pair = app.duetPairs.first(where: { $0.original.id == post.id || $0.response.id == post.id }) {
                LinkedPostChainView(posts: [], duetPair: pair)
            } else {
                let linked = app.posts.filter { $0.linkedPostID == post.id || $0.id == post.linkedPostID }
                LinkedPostChainView(posts: linked)
            }
        }
    }
}

// MARK: - Create Post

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
        ZStack {
            AnimatedMeshBackground(colors: [.vibrantPurple, .vibrantPink, .vibrantBlue])
                .ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    AppHeader(title: "Spill\nThe Tea", subtitle: "Step \(step) of 4")
                    progressBar
                    currentStep
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                        .id(step)
                        .animation(.spring(response: 0.42, dampingFraction: 0.78), value: step)
                    navButtons
                }
                .padding(20)
            }
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.15)).frame(height: 4)
                Capsule()
                    .fill(LinearGradient(colors: [.vibrantPink, .vibrantPurple], startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * (Double(step) / 4.0), height: 4)
                    .animation(.spring(response: 0.45, dampingFraction: 0.72), value: step)
            }
        }
        .frame(height: 4)
    }

    private var navButtons: some View {
        HStack(spacing: 10) {
            if step > 1 {
                Button("Back") {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.75)) { step -= 1 }
                }.secondaryPill()
            }
            Button(step == 4 ? "Post" : "Next") {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.75)) {
                    if step == 4 { publish() } else { step += 1 }
                }
            }.primaryPill()
        }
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
            Text("The story").font(.system(size: 20, weight: .black, design: .rounded)).foregroundStyle(.white)
            GeometricField(title: "Give it a title…", text: $title)
            GeometricField(title: "What happened?", text: $bodyText, axis: .vertical)
                .frame(minHeight: 120, alignment: .top)
            Toggle(isOn: $hidesTitle) {
                Text("Hide title from feed").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundStyle(.white.opacity(0.8))
            }.tint(.vibrantPink)
        }
    }

    private var rateStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Rate it").font(.system(size: 20, weight: .black, design: .rounded)).foregroundStyle(.white)
            starRow
            Text("Mood").font(.system(size: 14, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.7))
            moodPicker
            Text("Would you repeat?").font(.system(size: 14, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.7))
            repeatPicker
        }
    }

    private var starRow: some View {
        HStack(spacing: 12) {
            ForEach(1...5, id: \.self) { i in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                        rating = i
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                } label: {
                    Text("🍆")
                        .font(.system(size: 28))
                        .scaleEffect(i <= rating ? 1.2 : 1.0)
                        .opacity(i <= rating ? 1.0 : 0.28)
                        .animation(.spring(response: 0.28, dampingFraction: 0.5), value: rating)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    private var moodPicker: some View {
        let moods = ["Romantic", "Chaotic", "Emotional", "Playful", "Intense", "Chill"]
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(moods, id: \.self) { m in
                    Button(m) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) { mood = m }
                    }
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(Capsule().fill(mood == m ? Color.vibrantPink.opacity(0.8) : Color.white.opacity(0.1))
                        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: mood))
                    .foregroundStyle(.white).buttonStyle(.plain)
                }
            }
        }
    }

    private var repeatPicker: some View {
        HStack(spacing: 8) {
            ForEach(["Yes", "Maybe", "No"], id: \.self) { choice in
                Button(choice) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) { repeatChoice = choice }
                }
                .font(.system(size: 14, weight: .black, design: .rounded))
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(Capsule().fill(repeatChoice == choice ? Color.white.opacity(0.25) : Color.white.opacity(0.08))
                    .animation(.spring(response: 0.3, dampingFraction: 0.65), value: repeatChoice))
                .foregroundStyle(.white).buttonStyle(.plain)
            }
        }
    }

    private var detailsStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Details").font(.system(size: 20, weight: .black, design: .rounded)).foregroundStyle(.white)
            GeometricField(title: "Position (optional)", text: $position)
            Text("Duration").font(.system(size: 14, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.7))
            durationPicker
            Text("Location").font(.system(size: 14, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.7))
            locationPicker
            GeometricField(title: "Tags (comma separated)", text: $tags)
        }
    }

    private var durationPicker: some View {
        let opts = ["< 10 min", "10-30 min", "30-60 min", "1-2 hrs", "2+ hrs"]
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(opts, id: \.self) { d in
                    Button(d) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) { duration = d }
                    }
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Capsule().fill(duration == d ? Color.vibrantBlue.opacity(0.7) : Color.white.opacity(0.1)))
                    .foregroundStyle(.white).buttonStyle(.plain)
                }
            }
        }
    }

    private var locationPicker: some View {
        let locs = ["Home", "Their place", "Hotel", "Car", "Outdoors", "Other"]
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(locs, id: \.self) { l in
                    Button(l) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) { location = l }
                    }
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Capsule().fill(location == l ? Color.vibrantTeal.opacity(0.7) : Color.white.opacity(0.1)))
                    .foregroundStyle(.white).buttonStyle(.plain)
                }
            }
        }
    }

    private var sharingStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Privacy")
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)

            ForEach(PrivacySetting.allCases) { setting in
                PrivacyRow(setting: setting, selected: privacy == setting) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        privacy = setting
                    }
                }
            }

            Toggle(isOn: $disappearsIn24Hours) {
                Text("Disappears in 24 hours")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
            }.tint(.vibrantPink)
        }
    }


    private func publish() {
        let tagList = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let post = Post(
            id: UUID(), author: app.currentUser, title: title, body: bodyText,
            rating: rating, mood: mood, wouldRepeat: repeatChoice, position: position,
            duration: duration, location: location, privacy: privacy, tags: tagList,
            reactions: [], comments: [], linkedPostID: linkedPostID,
            hidesTitle: hidesTitle, postedAt: .now, isBookmarked: false,
            expiresAt: disappearsIn24Hours ? Date().addingTimeInterval(86400) : nil
        )
        app.addPost(post)
    }
    private struct PrivacyRow: View {
        let setting: PrivacySetting
        let selected: Bool
        let onTap: () -> Void

        var body: some View {
            Button(action: onTap) {
                HStack {
                    Text(setting.rawValue)
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color.vibrantPink)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(selected ? Color.white.opacity(0.18) : Color.white.opacity(0.07))
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)
                )
            }
            .buttonStyle(.plain)
        }
    }

}


// MARK: - Explore

struct ExploreView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var query = ""
    @State private var appeared = false

    private let cardTypes: [GraphicCardType] = [.vibrantPink, .vibrantPurple, .vibrantBlue, .vibrantTeal, .vibrantOrange, .red]

    var filtered: [Post] {
        if query.isEmpty { return app.posts }
        return app.posts.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.tags.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    AppHeader(title: "Explore", subtitle: "Find your vibe.")
                        .opacity(appeared ? 1 : 0)
                    searchBar
                    exploreCards
                }
                .padding(.horizontal, 18).padding(.top, 10).padding(.bottom, 34)
            }
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) { appeared = true }
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.5))
            TextField("Search posts, tags…", text: $query)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.white).tint(.vibrantPink)
        }
        .padding(14)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(.white.opacity(0.2), lineWidth: 1))
    }

    private var exploreCards: some View {
        let posts = Array(filtered.prefix(20).enumerated())
        return LazyVStack(spacing: 14) {
            ForEach(posts, id: \.element.id) { index, post in
                NavigationLink(destination: PostDetailView(post: post)) {
                    PostCard(post: post, compact: false, type: cardTypes[index % cardTypes.count])
                        .frame(minHeight: 180)
                }
                .buttonStyle(.plain)
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 20)
                .animation(.spring(response: 0.5, dampingFraction: 0.78).delay(Double(index) * 0.04), value: appeared)
            }
        }
    }
}

// MARK: - Activity

struct ActivityView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    AppHeader(title: "Activity", subtitle: "What's going on.").opacity(appeared ? 1 : 0)
                    activityList
                }
                .padding(.horizontal, 18).padding(.top, 10).padding(.bottom, 34)
            }
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) { appeared = true }
            }
        }
    }

    private var activityList: some View {
        let notes = Array(app.notifications.enumerated())
        return LazyVStack(spacing: 12) {
            ForEach(notes, id: \.element.id) { index, note in
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.vibrantPink, .vibrantPurple], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 42, height: 42)
                        Image(systemName: note.icon).font(.system(size: 16, weight: .black)).foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(note.title).font(.system(size: 14, weight: .black, design: .rounded))
                        Text(note.detail).font(.system(size: 12, weight: .semibold, design: .rounded)).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.12), lineWidth: 1))
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 16)
                .animation(.spring(response: 0.5, dampingFraction: 0.78).delay(Double(index) * 0.05), value: appeared)
            }
        }
    }
}

// MARK: - Profile

struct ProfileView: View {
    @EnvironmentObject private var app: AppViewModel
    var user: User
    @State private var appeared = false

    private let cardTypes: [GraphicCardType] = [.vibrantPink, .vibrantPurple, .vibrantBlue, .cream, .red]

    var userPosts: [Post] {
        app.posts.filter { $0.author.id == user.id }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    ProfileHeaderView(user: user, stats: app.stats)
                        .opacity(appeared ? 1 : 0)
                        .scaleEffect(appeared ? 1 : 0.94)
                    profileCards
                }
                .padding(.horizontal, 18).padding(.top, 20).padding(.bottom, 34)
            }
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) { appeared = true }
            }
            .navigationTitle("")
        }
    }

    private var profileCards: some View {
        let displayPosts: [Post] = userPosts.isEmpty ? Array(app.posts.prefix(8)) : userPosts
        let indexed = Array(displayPosts.enumerated())
        return LazyVStack(spacing: 14) {
            ForEach(indexed, id: \.element.id) { index, post in
                NavigationLink(destination: PostDetailView(post: post)) {
                    PostCard(post: post, compact: false, type: cardTypes[index % cardTypes.count])
                        .frame(minHeight: 180)
                }
                .buttonStyle(.plain)
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 20)
                .animation(.spring(response: 0.5, dampingFraction: 0.78).delay(Double(index) * 0.05), value: appeared)
            }
        }
    }
}


// MARK: - BackdropBlur definition (add/replace this)
struct BackdropBlur: UIViewRepresentable {
    var radius: CGFloat

    func makeUIView(context: Context) -> UIView {
        let effect: UIBlurEffect
        if #available(iOS 15.0, *) {
            effect = UIBlurEffect(style: .systemUltraThinMaterial)
        } else {
            effect = UIBlurEffect(style: .light)
        }
        let view = UIVisualEffectView(effect: effect)
        view.clipsToBounds = true
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // No update needed for static blur effect
    }
}

// MARK: - View extension for backdropBlur

extension View {
    func backdropBlur(radius: CGFloat) -> some View {
        background(BackdropBlur(radius: radius))
    }
}


// MARK: - SwipeableCardStack (replace topCard method body)

struct SwipeableCardStack: View {
    @Binding var posts: [Post]
    @State private var drag = CGSize.zero
    @State private var flyout = CGSize.zero

    var body: some View {
        ZStack {
            ForEach(posts.prefix(5).reversed()) { post in
                topCard(post: post)
            }
        }
        .frame(height: 350)
    }

    private func topCard(post: Post) -> some View {
        let cardOffset = CGSize(width: drag.width + flyout.width, height: drag.height + flyout.height)
        let rotation = Angle.degrees(Double(drag.width / 22))
        let progress = min(1, abs(drag.width) / 140)
        let positive = drag.width > 0
        let overlayColor: Color = positive ? .vibrantGreen : .afterPink

        return PostCard(post: post, type: .red)
            .scaleEffect(1 - progress * 0.03)
            .overlay(
                Group {
                    if drag.width != 0 {
                        LinearGradient(
                            colors: [overlayColor.opacity(Double(progress) * 0.22), .clear],
                            startPoint: positive ? .trailing : .leading,
                            endPoint: positive ? .leading : .trailing
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
            )
            .overlay(alignment: positive ? .topTrailing : .topLeading) {
                if drag.width != 0 {
                    SwipeStampView(positive: positive, progress: progress)
                        .padding(16)
                }
            }
            .offset(cardOffset)
            .rotationEffect(rotation)
            .animation(.interactiveSpring(), value: drag)
            .gesture(swipeGesture)
            .onAppear(perform: scheduleHintDismissal)
    }

    private var swipeGesture: some Gesture {
        DragGesture()
            .onChanged { drag = $0.translation }
            .onEnded { value in
                if abs(value.translation.width) > 120 {
                    withAnimation(.spring()) {
                        flyout = CGSize(width: value.translation.width > 0 ? 1000 : -1000, height: value.translation.height)
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        flyout = .zero
                        drag = .zero
                        posts.removeLast()
                    }
                } else {
                    withAnimation(.spring()) {
                        drag = .zero
                    }
                }
            }
    }

    private func scheduleHintDismissal() {
        // Implementation may be here
    }
}

// MARK: - SwipeHintView

struct SwipeHintView: View {
    @State private var appeared = false
    var body: some View {
        Text("Swipe to interact")
            .font(.footnote.bold())
            .foregroundStyle(Color.afterCream.opacity(0.8))
            .opacity(appeared ? 1 : 0)
            .onAppear {
                withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                    appeared = true
                }
            }
    }
}

// MARK: - SwipeStampView (insert this definition after SwipeHintView)

struct SwipeStampView: View {
    var positive: Bool
    var progress: CGFloat

    var body: some View {
        Text(positive ? "KEEP" : "SKIP")
            .font(.system(size: 15, weight: .black, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background((positive ? Color.vibrantGreen : Color.afterPink), in: Capsule())
            .foregroundStyle(.black)
            .rotationEffect(.degrees(positive ? -12 : 12))
            .opacity(Double(progress))
    }
}

