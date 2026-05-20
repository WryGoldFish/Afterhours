import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct BackdropBlur: UIViewRepresentable {
    var radius: CGFloat

    func makeUIView(context: Context) -> UIView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: .light))
        DispatchQueue.main.async {
            view.superview?.insertSubview(UIVisualEffectView(effect: UIBlurEffect(style: .light)), belowSubview: view)
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

extension View {
    func backdropBlur(radius: CGFloat) -> some View {
        self.blur(radius: radius * 0.1)
    }
}

extension Color {
    static let afterCream = Color("AfterCream", bundle: nil).fallback(light: Color(red: 0.88, green: 0.86, blue: 0.79), dark: Color(red: 0.06, green: 0.06, blue: 0.05))
    static let afterPink = Color("AfterPink", bundle: nil).fallback(light: Color(red: 1.0, green: 0.12, blue: 0.06), dark: Color(red: 1.0, green: 0.18, blue: 0.10))
    static let afterYellow = Color("AfterYellow", bundle: nil).fallback(light: Color(red: 1.0, green: 0.78, blue: 0.18), dark: Color(red: 1.0, green: 0.78, blue: 0.18))
    static let afterBlue = Color("AfterBlue", bundle: nil).fallback(light: Color(red: 0.08, green: 0.24, blue: 0.95), dark: Color(red: 0.35, green: 0.50, blue: 1.0))
    static let afterInk = Color("AfterInk", bundle: nil).fallback(light: .black, dark: Color(red: 0.88, green: 0.86, blue: 0.79))
    static let afterMuted = Color.afterInk.opacity(0.48)
    
    // Modern vibrant colors
    static let vibrantPink = Color(red: 0.95, green: 0.42, blue: 0.60)
    static let vibrantPurple = Color(red: 0.78, green: 0.35, blue: 0.92)
    static let vibrantBlue = Color(red: 0.40, green: 0.72, blue: 1.0)
    static let vibrantTeal = Color(red: 0.27, green: 0.82, blue: 0.85)
    static let vibrantOrange = Color(red: 1.0, green: 0.68, blue: 0.40)
    static let vibrantGreen = Color(red: 0.45, green: 0.88, blue: 0.62)

    func fallback(light: Color, dark: Color) -> Color { light }
}

enum GraphicCardType {
    case red
    case cream
    case black
    case vibrantPink
    case vibrantBlue
    case vibrantPurple
    case vibrantOrange
    case vibrantTeal

    var background: Color {
        switch self {
        case .red: .afterPink
        case .cream: .afterCream
        case .black: .black
        case .vibrantPink: .vibrantPink
        case .vibrantBlue: .vibrantBlue
        case .vibrantPurple: .vibrantPurple
        case .vibrantOrange: .vibrantOrange
        case .vibrantTeal: .vibrantTeal
        }
    }

    var foreground: Color {
        switch self {
        case .red, .cream: .black
        case .black: .afterCream
        case .vibrantPink, .vibrantBlue, .vibrantPurple, .vibrantOrange, .vibrantTeal: .white
        }
    }

    var shape: Color {
        switch self {
        case .red: .black
        case .cream: .afterPink
        case .black: .afterPink
        case .vibrantPink: .white.opacity(0.3)
        case .vibrantBlue: .white.opacity(0.3)
        case .vibrantPurple: .white.opacity(0.3)
        case .vibrantOrange: .white.opacity(0.3)
        case .vibrantTeal: .white.opacity(0.3)
        }
    }

    var alternate: GraphicCardType {
        switch self {
        case .red: .cream
        case .cream: .red
        case .black: .red
        case .vibrantPink: .vibrantBlue
        case .vibrantBlue: .vibrantPink
        case .vibrantPurple: .vibrantTeal
        case .vibrantOrange: .vibrantPurple
        case .vibrantTeal: .vibrantOrange
        }
    }
}

enum GeometricVariant: CaseIterable {
    case disc
    case donut
    case eclipse
    case split
}

struct AppHeader: View {
    var title: String
    var subtitle: String? = nil
    var trailingIcon: String? = "chevron.down"

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 31, weight: .black, design: .rounded))
                    .lineSpacing(-5)
                    .tracking(0)
                    .minimumScaleFactor(0.82)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.7))
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 12)
            if let trailingIcon {
                Image(systemName: trailingIcon)
                    .font(.system(size: 15, weight: .black))
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
        }
        .foregroundStyle(Color.white)
    }
}

struct GeometricField: View {
    var title: String
    @Binding var text: String
    var axis: Axis = .horizontal

    var body: some View {
        TextField(title, text: $text, axis: axis)
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .textInputAutocapitalization(.sentences)
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(Color.afterInk.opacity(0.07), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(alignment: .bottom) { Rectangle().fill(Color.afterInk.opacity(0.12)).frame(height: 1) }
    }
}

struct GeometricSecureField: View {
    var title: String
    @Binding var text: String

    var body: some View {
        SecureField(title, text: $text)
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(Color.afterInk.opacity(0.07), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(alignment: .bottom) { Rectangle().fill(Color.afterInk.opacity(0.12)).frame(height: 1) }
    }
}

struct GeometricButtonStyle: ButtonStyle {
    var fill: Color
    var foreground: Color
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: compact ? 14 : 16, weight: .black, design: .rounded))
            .frame(maxWidth: .infinity)
            .padding(.vertical, compact ? 12 : 17)
            .padding(.horizontal, 16)
            .background(fill, in: CircleCapsule())
            .foregroundStyle(foreground)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

struct CircleCapsule: Shape {
    func path(in rect: CGRect) -> Path {
        Capsule(style: .continuous).path(in: rect)
    }
}

extension View {
    func primaryPill() -> some View {
        buttonStyle(GeometricButtonStyle(fill: .black, foreground: .afterCream))
    }

    func secondaryPill() -> some View {
        buttonStyle(GeometricButtonStyle(fill: .afterInk.opacity(0.08), foreground: .afterInk))
    }

    func redPill(compact: Bool = false) -> some View {
        buttonStyle(GeometricButtonStyle(fill: .afterPink, foreground: .black, compact: compact))
    }

    func posterBadge(type: GraphicCardType) -> some View {
        font(.system(size: 12, weight: .black, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(type.foreground.opacity(type == .black ? 0.14 : 0.09), in: Capsule())
            .foregroundStyle(type.foreground.opacity(0.72))
    }
    
    func glassCard() -> some View {
        background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .backdropBlur(radius: 20)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
    }
}

struct GeometricCardBackground: View {
    var type: GraphicCardType
    var variant: GeometricVariant

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                // Glassmorphic base
                LinearGradient(
                    gradient: Gradient(colors: [
                        type.background.opacity(0.85),
                        type.background.opacity(0.75)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .opacity(0.9)

                switch variant {
                case .disc:
                    Circle()
                        .fill(type.shape)
                        .frame(width: proxy.size.width * 0.74, height: proxy.size.width * 0.74)
                        .offset(x: -proxy.size.width * 0.02, y: proxy.size.height * 0.06)
                    Circle()
                        .fill(type.background)
                        .frame(width: proxy.size.width * 0.18, height: proxy.size.width * 0.18)
                        .offset(x: -proxy.size.width * 0.24, y: proxy.size.height * 0.24)
                case .donut:
                    ZStack {
                        Circle().fill(type.shape)
                        Circle().fill(type.background).frame(width: proxy.size.width * 0.30, height: proxy.size.width * 0.30)
                    }
                    .frame(width: proxy.size.width * 0.78, height: proxy.size.width * 0.78)
                    .offset(y: -proxy.size.height * 0.12)
                    Circle()
                        .fill(type.shape.opacity(0.25))
                        .frame(width: proxy.size.width * 0.36, height: proxy.size.width * 0.36)
                        .offset(x: proxy.size.width * 0.22, y: -proxy.size.height * 0.2)
                case .eclipse:
                    Circle()
                        .fill(type.shape)
                        .frame(width: proxy.size.width * 0.88, height: proxy.size.width * 0.88)
                        .offset(x: proxy.size.width * 0.04, y: -proxy.size.height * 0.18)
                    Circle()
                        .fill(type.background)
                        .frame(width: proxy.size.width * 0.64, height: proxy.size.width * 0.64)
                        .offset(x: proxy.size.width * 0.24, y: -proxy.size.height * 0.2)
                case .split:
                    Circle()
                        .fill(type.shape)
                        .frame(width: proxy.size.width * 0.70, height: proxy.size.width * 0.70)
                        .offset(x: -proxy.size.width * 0.30, y: -proxy.size.height * 0.18)
                    Circle()
                        .fill(type.shape)
                        .frame(width: proxy.size.width * 0.48, height: proxy.size.width * 0.48)
                        .offset(x: proxy.size.width * 0.36, y: proxy.size.height * 0.12)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.25), radius: 16, x: 0, y: 8)
    }
}

struct RatingEmojiView: View {
    @EnvironmentObject private var preferences: RatingPreferences
    var rating: Int
    var size: CGFloat = 24
    var interactive = false
    var onSelect: ((Int) -> Void)?

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { value in
                Text(preferences.selectedEmoji.rawValue)
                    .font(.system(size: size))
                    .opacity(value <= rating ? 1 : 0.16)
                    .onTapGesture { onSelect?(value) }
            }
        }
    }
}

struct RatingEmojiPicker: View {
    @EnvironmentObject private var preferences: RatingPreferences
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...5, id: \.self) { value in
                Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.62)) { rating = value }
                } label: {
                    VStack(spacing: 6) {
                        Text(preferences.selectedEmoji.rawValue)
                            .font(.system(size: value == rating ? 40 : 28))
                        Text("\(value)")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                    }
                    .frame(maxWidth: .infinity, minHeight: 82)
                    .background(value == rating ? Color.afterPink : Color.afterInk.opacity(0.07), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .foregroundStyle(.black)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct AnonAvatarView: View {
    var size: CGFloat = 42

    var body: some View {
        ZStack {
            Circle().fill(Color.afterInk)
            Image(systemName: "theatermasks.fill")
                .font(.system(size: size * 0.42, weight: .black))
                .foregroundStyle(Color.afterCream)
        }
        .frame(width: size, height: size)
    }
}

struct BlurredTitleView: View {
    @EnvironmentObject private var preferences: RatingPreferences
    var title: String
    var isHidden: Bool
    @State private var isRevealed = false

    private var shouldBlur: Bool { isHidden && !isRevealed }

    var body: some View {
        Text(title)
            .font(.system(size: 30, weight: .black, design: .rounded))
            .lineLimit(3)
            .minimumScaleFactor(0.72)
            .blur(radius: shouldBlur ? 7 : 0)
        .onReceive(NotificationCenter.default.publisher(for: .deviceDidShake)) { _ in
            guard preferences.shakeToRevealTitles else { return }
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            isRevealed = true
        }
    }
}

extension Notification.Name {
    static let deviceDidShake = Notification.Name("deviceDidShake")
}

struct ShakeDetectorView: UIViewRepresentable {
    func makeUIView(context: Context) -> ShakeDetectorUIView {
        let view = ShakeDetectorUIView()
        DispatchQueue.main.async { view.becomeFirstResponder() }
        return view
    }

    func updateUIView(_ uiView: ShakeDetectorUIView, context: Context) {
        if !uiView.isFirstResponder { DispatchQueue.main.async { uiView.becomeFirstResponder() } }
    }
}

final class ShakeDetectorUIView: UIView {
    override var canBecomeFirstResponder: Bool { true }

    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake { NotificationCenter.default.post(name: .deviceDidShake, object: nil) }
        super.motionEnded(motion, with: event)
    }
}

struct ReactionEmojiButton: View {
    var emoji: String
    var initialCount: Int
    @State private var selected = false
    @State private var count: Int
    @State private var burst = false

    init(emoji: String, count: Int) {
        self.emoji = emoji
        initialCount = count
        _count = State(initialValue: count)
    }

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                selected.toggle()
                count += selected ? 1 : -1
                burst.toggle()
            }
        } label: {
            HStack(spacing: 4) {
                Text(emoji).font(.system(size: 18)).scaleEffect(selected ? 1.18 : 1)
                Text("\(count)").font(.system(size: 12, weight: .black, design: .rounded))
            }
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(selected ? Color.afterPink : Color.afterInk.opacity(0.08), in: Capsule())
            .foregroundStyle(.black)
        }
        .buttonStyle(.plain)
    }
}

struct ReactionPickerView: View {
    var reactions: [Reaction] = MockData.reactions
    var compact = false

    var body: some View {
        HStack(spacing: 7) {
            ForEach(reactions.prefix(compact ? 3 : 8)) { reaction in
                ReactionEmojiButton(emoji: reaction.emoji, count: reaction.count)
            }
        }
    }
}

struct PostCard: View {
    @EnvironmentObject private var preferences: RatingPreferences
    var post: Post
    var accent: Color = .afterPink
    var compact = false
    var type: GraphicCardType = .red
    @State private var flipped = false

    private var variant: GeometricVariant {
        GeometricVariant.allCases[abs(post.id.hashValue) % GeometricVariant.allCases.count]
    }
    
    private var vibrantType: GraphicCardType {
        let types: [GraphicCardType] = [.vibrantPink, .vibrantBlue, .vibrantPurple, .vibrantOrange, .vibrantTeal]
        return types[abs(post.id.hashValue) % types.count]
    }

    var body: some View {
        ZStack {
            cardFace(type: flipped ? vibrantType.alternate : vibrantType)
                .opacity(flipped ? 0 : 1)
                .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            cardBack(type: vibrantType.alternate)
                .opacity(flipped ? 1 : 0)
                .rotation3DEffect(.degrees(flipped ? 0 : -180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(maxWidth: .infinity)
        .frame(height: compact ? 245 : 510)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onTapGesture {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(response: 0.42, dampingFraction: 0.76)) { flipped.toggle() }
        }
    }

    private func cardFace(type: GraphicCardType) -> some View {
        ZStack(alignment: .topLeading) {
            GeometricCardBackground(type: type, variant: variant)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    BlurredTitleView(title: post.title, isHidden: post.hidesTitle)
                        .foregroundStyle(type.foreground)
                    Spacer(minLength: 12)
                    if post.expiresAt != nil {
                        Image(systemName: "hourglass")
                            .font(.system(size: 16, weight: .black))
                            .foregroundStyle(type.foreground)
                    }
                }
                badgeRow(type: type)
                    .padding(.top, 10)
                Spacer()
                if !compact {
                    Text(post.mood)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(type.foreground.opacity(0.48))
                }
                HStack(alignment: .bottom) {
                    authorPill(type: type)
                    Spacer()
                    VStack(alignment: .trailing, spacing: -4) {
                        Text(preferences.selectedEmoji.rawValue)
                            .font(.system(size: compact ? 28 : 38))
                        Text("\(post.rating)")
                            .font(.system(size: compact ? 52 : 76, weight: .black, design: .rounded))
                            .foregroundStyle(type.foreground)
                    }
                }
                if !compact {
                    ReactionBottomStrip(post: post, type: type)
                        .padding(.top, 12)
                }
            }
            .padding(compact ? 16 : 22)
        }
    }

    private func cardBack(type: GraphicCardType) -> some View {
        ZStack(alignment: .topLeading) {
            GeometricCardBackground(type: type, variant: .donut)
            VStack(alignment: .leading, spacing: 15) {
                Text(post.title)
                    .font(.system(size: compact ? 22 : 30, weight: .black, design: .rounded))
                    .lineLimit(3)
                Text(post.body)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .lineSpacing(2)
                    .lineLimit(compact ? 5 : 10)
                    .foregroundStyle(type.foreground.opacity(0.72))
                HStack(spacing: 8) {
                    if post.linkedPostID != nil || post.isDuet { Label("Chain", systemImage: "link") }
                    Label("\(post.comments.count)", systemImage: "text.bubble.fill")
                }
                .font(.system(size: 13, weight: .black, design: .rounded))
                Spacer()
                ReactionPickerView(reactions: post.reactions, compact: true)
            }
            .foregroundStyle(type.foreground)
            .padding(compact ? 16 : 24)
        }
    }

    private func badgeRow(type: GraphicCardType) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if post.isDuet { Label("Duet", systemImage: "link").posterBadge(type: type) }
            if let circleName = post.circleName { Label(circleName, systemImage: "circle.hexagongrid.fill").posterBadge(type: type) }
            if post.mutualReactions > 0 { Text("\(post.mutualReactions) mutual reactions").posterBadge(type: type) }
        }
    }

    private func authorPill(type: GraphicCardType) -> some View {
        HStack(spacing: 7) {
            Image(systemName: post.isAnonymous ? "theatermasks.fill" : "person.fill")
            Text(post.isAnonymous ? "Hidden" : "@\(post.author.username)")
        }
        .font(.system(size: 12, weight: .black, design: .rounded))
        .foregroundStyle(type.foreground.opacity(0.70))
    }
}

struct ReactionBottomStrip: View {
    var post: Post
    var type: GraphicCardType

    var body: some View {
        HStack(spacing: 10) {
            ReactionPickerView(reactions: post.reactions, compact: true)
            Spacer()
            if let expiresAt = post.expiresAt {
                Text(expiryText(expiresAt))
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(type.foreground.opacity(0.60))
            }
        }
    }

    private func expiryText(_ date: Date) -> String {
        let hours = max(0, Int(date.timeIntervalSinceNow / 3600))
        return "\(hours)h"
    }
}

struct HotRightNowStrip: View {
    var posts: [Post]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Hot right now")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(Color.afterInk)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(posts.enumerated()), id: \.element.id) { index, post in
                        NavigationLink { PostDetailView(post: post) } label: {
                            HotMiniCard(post: post, type: index.isMultiple(of: 2) ? .cream : .black)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct HotMiniCard: View {
    @EnvironmentObject private var preferences: RatingPreferences
    var post: Post
    var type: GraphicCardType

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GeometricCardBackground(type: type, variant: .donut)
            VStack(alignment: .leading) {
                HStack {
                    Text("\(post.reactionCount)")
                    Spacer()
                    Text("🔥")
                }
                Spacer()
                Text("\(preferences.selectedEmoji.rawValue) \(post.rating)")
                    .font(.system(size: 24, weight: .black, design: .rounded))
            }
            .font(.system(size: 12, weight: .black, design: .rounded))
            .foregroundStyle(type.foreground)
            .padding(12)
        }
        .frame(width: 112, height: 126)
    }
}

struct SwipeableCardStack: View {
    @Binding var posts: [Post]
    @EnvironmentObject private var adManager: AdManager
    @GestureState private var drag = CGSize.zero
    @State private var gone: [Post] = []
    @State private var flyout = CGSize.zero
    @State private var showHint = !UserDefaults.standard.bool(forKey: "didShowSwipeHint")

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                if posts.isEmpty {
                    EmptyDeckView()
                }
                ForEach(Array(posts.prefix(3).enumerated()).reversed(), id: \.element.id) { index, post in
                    if index == 0 {
                        topCard(post: post)
                    } else {
                        PostCard(post: post, compact: false, type: index.isMultiple(of: 2) ? .cream : .black)
                            .scaleEffect(1 - CGFloat(index) * 0.052)
                            .offset(y: CGFloat(index * 20))
                    }
                }
                if showHint { SwipeHintView() }
            }
            .frame(minHeight: 526)
            Button { adManager.showRewardedAd { restorePrevious() } } label: {
                Label("Undo last swipe", systemImage: "arrow.uturn.left")
            }
            .secondaryPill()
            .disabled(gone.isEmpty)
            .opacity(gone.isEmpty ? 0.42 : 1)
        }
    }

    private func topCard(post: Post) -> some View {
        let cardOffset = CGSize(width: drag.width + flyout.width, height: drag.height + flyout.height)
        let rotation = Angle.degrees(Double(drag.width / 22))

        return PostCard(post: post, type: .red)
            .offset(cardOffset)
            .rotationEffect(rotation)
            .animation(.interactiveSpring(), value: drag)
            .gesture(swipeGesture)
            .onAppear(perform: scheduleHintDismissal)
    }

    private var swipeGesture: some Gesture {
        DragGesture()
            .updating($drag) { value, state, _ in
                state = value.translation
            }
            .onEnded { value in
                if abs(value.translation.width) > 120 {
                    dismiss(direction: value.translation.width > 0 ? 1 : -1)
                } else {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                        flyout = .zero
                    }
                }
            }
    }

    private func scheduleHintDismissal() {
        guard showHint else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showHint = false
            UserDefaults.standard.set(true, forKey: "didShowSwipeHint")
        }
    }

    private func dismiss(direction: CGFloat) {
        guard let first = posts.first else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        gone.append(first)
        withAnimation(.spring(response: 0.36, dampingFraction: 0.76)) { flyout = CGSize(width: direction * 900, height: 110) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { posts.removeFirst(); flyout = .zero }
    }

    private func restorePrevious() {
        guard let previous = gone.popLast() else { return }
        posts.insert(previous, at: 0)
        flyout = CGSize(width: -700, height: 80)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) { flyout = .zero }
    }
}

struct EmptyDeckView: View {
    var body: some View {
        ZStack {
            GeometricCardBackground(type: .cream, variant: .disc)
            Text("You\'ve seen\nthem all")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(22)
        }
        .frame(height: 510)
    }
}

struct SwipeHintView: View {
    @State private var offset: CGFloat = 0

    var body: some View {
        Image(systemName: "arrow.left.and.right")
            .font(.system(size: 17, weight: .black))
            .frame(width: 54, height: 36)
            .background(Color.black, in: Capsule())
            .foregroundStyle(Color.afterCream)
            .offset(x: offset)
            .allowsHitTesting(false)
            .onAppear { withAnimation(.easeInOut(duration: 0.72).repeatCount(2, autoreverses: true)) { offset = -58 } }
    }
}

struct CircularStatChart: View {
    var stats: ProfileStats
    var type: GraphicCardType = .cream

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) * 0.31
            let line = min(size.width, size.height) * 0.17
            let values: [Double] = [stats.averageRating / 5, 0.70, 0.46, 0.60]
            var start = -96.0
            for (index, value) in values.enumerated() {
                var path = Path()
                path.addArc(center: center, radius: radius, startAngle: .degrees(start), endAngle: .degrees(start + 72 * value), clockwise: false)
                let color: Color = index.isMultiple(of: 2) ? .afterPink : .black.opacity(type == .black ? 0.82 : 0.20)
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: line, lineCap: .round))
                start += 86
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct StatsScreen: View {
    var stats: ProfileStats

    var body: some View {
        ZStack(alignment: .topLeading) {
            GeometricCardBackground(type: .cream, variant: .donut)
            VStack(alignment: .leading, spacing: 0) {
                AppHeader(title: "The Best\nCategories", trailingIcon: "chevron.down")
                Spacer()
                CircularStatChart(stats: stats)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                Spacer()
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stats.commonMood)
                        Text(stats.topPosition)
                    }
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.afterMuted)
                    Text("\(stats.linkedChains)")
                        .font(.system(size: 31, weight: .regular, design: .rounded))
                    Spacer()
                    Text(String(format: "%.0f", stats.averageRating * 14.5))
                        .font(.system(size: 70, weight: .regular, design: .rounded))
                        .monospacedDigit()
                }
            }
            .padding(24)
        }
        .frame(minHeight: 540)
        .background(Color.afterCream.ignoresSafeArea())
    }
}

struct MoodChipPicker: View {
    var moods: [String] = ["Romantic", "Spontaneous", "Adventurous", "Cosy", "Chaotic", "Tender", "Spicy"]
    @Binding var selection: String

    var body: some View {
        FlowLayout(items: moods) { mood in
            Button(mood) { selection = mood }
                .font(.system(size: 13, weight: .black, design: .rounded))
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(selection == mood ? AnyShapeStyle(Color.afterPink) : AnyShapeStyle(Color.afterInk.opacity(0.07)), in: Capsule())
                .foregroundStyle(.black)
                .buttonStyle(.plain)
        }
    }
}

struct FlowLayout<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let items: Data
    let content: (Data.Element) -> Content

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 102), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(Array(items), id: \.self) { content($0) }
        }
    }
}

struct LinkedPostChainView: View {
    var posts: [Post]
    var duetPair: DuetPair? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(duetPair == nil ? "Story chains" : "Duet", systemImage: "link")
                .font(.system(size: 18, weight: .black, design: .rounded))
            if let duetPair {
                DuetPairView(pair: duetPair)
            } else if posts.isEmpty {
                Text("No linked stories yet.")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.afterMuted)
            } else {
                ForEach(posts.prefix(3)) { post in
                    HStack(spacing: 12) {
                        Circle().fill(Color.afterPink).frame(width: 12, height: 12)
                        Text(post.title)
                            .font(.system(size: 15, weight: .black, design: .rounded))
                    }
                }
            }
        }
        .padding(16)
        .background(Color.afterInk.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct DuetPairView: View {
    var pair: DuetPair

    var body: some View {
        HStack(spacing: 8) {
            PostCard(post: pair.original, compact: true, type: .cream)
            Image(systemName: "link")
                .font(.system(size: 15, weight: .black))
                .frame(width: 34, height: 34)
                .background(Color.afterPink, in: Circle())
                .zIndex(2)
            PostCard(post: pair.response, compact: true, type: .red)
        }
    }
}

struct WrappedShareImage: Transferable {
    let image: UIImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { item in
            item.image.pngData() ?? Data()
        }
        .suggestedFileName("afterhours-wrapped.png")
    }
}

struct VibeWrappedCard: View {
    var stats: ProfileStats
    @State private var renderedImage: UIImage?

    var body: some View {
        Group {
            if let renderedImage {
                ShareLink(
                    item: WrappedShareImage(image: renderedImage),
                    preview: SharePreview("Your month, unwrapped.", image: Image(uiImage: renderedImage))
                ) {
                    wrappedGraphic
                }
            } else {
                wrappedGraphic
            }
        }
        .buttonStyle(.plain)
        .onAppear { renderCard() }
    }

    private var wrappedGraphic: some View {
        ZStack(alignment: .topLeading) {
            GeometricCardBackground(type: .black, variant: .eclipse)
            VStack(alignment: .leading, spacing: 12) {
                Text("Your month\nunwrapped")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .lineSpacing(-5)
                Spacer()
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Mood  \(stats.commonMood)")
                        Text("Position  \(stats.topPosition)")
                        Text("Reaction  \(stats.topReaction)")
                        Text("Posts  \(stats.totalPosts)")
                    }
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(Color.afterCream.opacity(0.68))
                    Spacer()
                    Text(String(format: "%.1f", stats.averageRating))
                        .font(.system(size: 66, weight: .regular, design: .rounded))
                }
            }
            .foregroundStyle(Color.afterCream)
            .padding(22)
        }
        .frame(height: 360)
    }

    private func renderCard() {
        let renderer = ImageRenderer(content: wrappedGraphic.frame(width: 360, height: 360))
        if let uiImage = renderer.uiImage { renderedImage = uiImage }
    }
}

struct PromptProvider {
    static func promptForToday() -> String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let prompts = loadPrompts()
        return prompts[(day - 1) % prompts.count]
    }

    private static func loadPrompts() -> [String] {
        guard let url = Bundle.main.url(forResource: "DailyPrompts", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([DailyPrompt].self, from: data),
              !decoded.isEmpty else {
            return MockData.dailyPrompts
        }
        return decoded.sorted { $0.id < $1.id }.map(\.text)
    }
}

struct DailyPromptCard: View {
    var onUse: (String) -> Void
    @State private var isDismissed = false

    private var prompt: String { PromptProvider.promptForToday() }

    var body: some View {
        if !isDismissed {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Prompt")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundStyle(Color.afterMuted)
                    Text(prompt)
                        .font(.system(size: 17, weight: .black, design: .rounded))
                }
                Spacer()
                Button { onUse(prompt) } label: { Image(systemName: "wand.and.stars") }
                    .frame(width: 42, height: 42)
                    .background(Color.afterPink, in: Circle())
                    .foregroundStyle(.black)
                Button { isDismissed = true } label: { Image(systemName: "xmark") }
                    .font(.system(size: 12, weight: .black))
                    .foregroundStyle(Color.afterMuted)
            }
            .padding(16)
            .background(Color.afterInk.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

struct StreakBadge: View {
    var weeks: Int

    var body: some View {
        Text("🔥 \(weeks)-week streak")
            .font(.system(size: 14, weight: .black, design: .rounded))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.afterPink, in: Capsule())
            .foregroundStyle(.black)
            .onAppear { StreakNotificationManager.shared.scheduleSundayReminderIfNeeded(streakWeeks: weeks) }
    }
}

struct CirclesView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var name = ""
    @State private var emoji = "💌"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                AppHeader(title: "Private\nCircles", subtitle: "Rooms for specific stories.", trailingIcon: nil)
                VStack(spacing: 10) {
                    GeometricField(title: "Circle name", text: $name)
                    GeometricField(title: "Emoji", text: $emoji)
                    Button("Create Circle") {
                        let circle = CircleRecord(id: UUID(), name: name.isEmpty ? "New Circle" : name, emoji: emoji, members: [app.currentUser], posts: [])
                        app.circles.insert(circle, at: 0)
                        name = ""
                    }
                    .redPill()
                }
                ForEach(app.circles) { circle in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            Text(circle.emoji)
                                .font(.system(size: 42))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(circle.name)
                                    .font(.system(size: 27, weight: .black, design: .rounded))
                                Text("\(circle.members.count) members")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.afterMuted)
                            }
                        }
                        ForEach(circle.posts.prefix(2)) { PostCard(post: $0, compact: true, type: .cream) }
                    }
                    .padding(18)
                    .background(Color.afterInk.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
            .padding(20)
        }
        .background(Color.afterCream.ignoresSafeArea())
        .navigationTitle("Circles")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TabIconView: View {
    var tab: AppTab
    var selection: AppTab

    private var isCreate: Bool { tab == .create }
    private var isSelected: Bool { selection == tab }

    private var backgroundCircle: some View {
        Group {
            if isCreate {
                Circle()
                    .fill(LinearGradient(gradient: Gradient(colors: [.vibrantPink, .vibrantOrange]), startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 58, height: 58)
            } else if isSelected {
                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 44, height: 44)
            } else {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 44, height: 44)
            }
        }
    }

    private var iconImage: some View {
        Image(systemName: tab.icon)
            .font(.system(size: isCreate ? 22 : 17, weight: .black))
            .foregroundStyle(isCreate ? .black : (isSelected ? .white : .white.opacity(0.6)))
    }

    var body: some View {
        ZStack {
            backgroundCircle
            iconImage
        }
    }
}

struct GlassTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 10) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button { selection = tab } label: {
                    TabIconView(tab: tab, selection: selection)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.white.opacity(0.08), in: Capsule())
        .backdropBlur(radius: 20)
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.25), radius: 16, x: 0, y: 8)
        .padding(.bottom, 14)
    }
}

struct AdOverlayView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.34).ignoresSafeArea()
            ZStack {
                GeometricCardBackground(type: .cream, variant: .donut)
                VStack(spacing: 16) {
                    ProgressView().tint(.black)
                    Text("One quick\nmoment")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .multilineTextAlignment(.center)
                    Text("Unlocking your undo.")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.afterMuted)
                }
                .padding(26)
            }
            .frame(width: 280, height: 280)
        }
    }
}
