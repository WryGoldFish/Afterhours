import SwiftUI
import UIKit
import UniformTypeIdentifiers

// MARK: - Liquid Glass Blur

struct LiquidGlassBackground: UIViewRepresentable {
    var style: UIBlurEffect.Style = .systemUltraThinMaterial

    func makeUIView(context: Context) -> UIVisualEffectView {
        let blur = UIBlurEffect(style: style)
        let view = UIVisualEffectView(effect: blur)
        return view
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

struct BackdropBlur: UIViewRepresentable {
    var radius: CGFloat

    func makeUIView(context: Context) -> UIView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

extension View {
    func backdropBlur(radius: CGFloat) -> some View {
        self.background(LiquidGlassBackground())
    }
}

// MARK: - Colors

extension Color {
    static let afterCream = Color("AfterCream", bundle: nil).fallback(light: Color(red: 0.88, green: 0.86, blue: 0.79), dark: Color(red: 0.06, green: 0.06, blue: 0.05))
    static let afterPink = Color("AfterPink", bundle: nil).fallback(light: Color(red: 1.0, green: 0.12, blue: 0.06), dark: Color(red: 1.0, green: 0.18, blue: 0.10))
    static let afterYellow = Color("AfterYellow", bundle: nil).fallback(light: Color(red: 1.0, green: 0.78, blue: 0.18), dark: Color(red: 1.0, green: 0.78, blue: 0.18))
    static let afterBlue = Color("AfterBlue", bundle: nil).fallback(light: Color(red: 0.08, green: 0.24, blue: 0.95), dark: Color(red: 0.35, green: 0.50, blue: 1.0))
    static let afterInk = Color("AfterInk", bundle: nil).fallback(light: .black, dark: Color(red: 0.88, green: 0.86, blue: 0.79))
    static let afterMuted = Color.afterInk.opacity(0.48)

    static let vibrantPink = Color(red: 0.95, green: 0.42, blue: 0.60)
    static let vibrantPurple = Color(red: 0.78, green: 0.35, blue: 0.92)
    static let vibrantBlue = Color(red: 0.40, green: 0.72, blue: 1.0)
    static let vibrantTeal = Color(red: 0.27, green: 0.82, blue: 0.85)
    static let vibrantOrange = Color(red: 1.0, green: 0.68, blue: 0.40)
    static let vibrantGreen = Color(red: 0.45, green: 0.88, blue: 0.62)

    func fallback(light: Color, dark: Color) -> Color { light }
}

// MARK: - Card Types

enum GraphicCardType {
    case red, cream, black, vibrantPink, vibrantBlue, vibrantPurple, vibrantOrange, vibrantTeal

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
        default: .white.opacity(0.25)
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
    case disc, donut, eclipse, split
}

// MARK: - App Header

struct AppHeader: View {
    var title: String
    var subtitle: String? = nil
    var trailingIcon: String? = "chevron.down"

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 31, weight: .black, design: .rounded))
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

// MARK: - Fields

struct GeometricField: View {
    var title: String
    @Binding var text: String
    var axis: Axis = .horizontal
    @FocusState private var focused: Bool

    var body: some View {
        TextField(title, text: $text, axis: axis)
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .textInputAutocapitalization(.sentences)
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.white.opacity(focused ? 0.18 : 0.10))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: focused)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.white.opacity(focused ? 0.5 : 0.2), lineWidth: 1)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: focused)
            )
            .focused($focused)
    }
}

struct GeometricSecureField: View {
    var title: String
    @Binding var text: String
    @FocusState private var focused: Bool

    var body: some View {
        SecureField(title, text: $text)
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.white.opacity(focused ? 0.18 : 0.10))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: focused)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.white.opacity(focused ? 0.5 : 0.2), lineWidth: 1)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: focused)
            )
            .focused($focused)
    }
}

// MARK: - Liquid Glass Button Style

struct LiquidButtonStyle: ButtonStyle {
    var fill: Color
    var foreground: Color
    var compact: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: compact ? 14 : 16, weight: .black, design: .rounded))
            .frame(maxWidth: .infinity)
            .padding(.vertical, compact ? 12 : 17)
            .padding(.horizontal, 16)
            .background(
                Capsule(style: .continuous)
                    .fill(fill)
                    .overlay(
                        Capsule(style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.25), .clear],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            )
                    )
            )
            .foregroundStyle(foreground)
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

typealias GeometricButtonStyle = LiquidButtonStyle

struct CircleCapsule: Shape {
    func path(in rect: CGRect) -> Path {
        Capsule(style: .continuous).path(in: rect)
    }
}

extension View {
    func primaryPill() -> some View {
        buttonStyle(LiquidButtonStyle(fill: .black, foreground: .afterCream))
    }
    func secondaryPill() -> some View {
        buttonStyle(LiquidButtonStyle(fill: .white.opacity(0.15), foreground: .white))
    }
    func redPill(compact: Bool = false) -> some View {
        buttonStyle(LiquidButtonStyle(fill: .afterPink, foreground: .black, compact: compact))
    }
    func posterBadge(type: GraphicCardType) -> some View {
        font(.system(size: 12, weight: .black, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(type.foreground.opacity(0.12), in: Capsule())
            .foregroundStyle(type.foreground.opacity(0.72))
    }
    func glassCard() -> some View {
        background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(.white.opacity(0.25), lineWidth: 1)
                )
        )
    }
}

// MARK: - Liquid Glass Tab Bar

struct GlassTabBar: View {
    @Binding var selection: AppTab
    @Namespace private var tabNamespace

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                        selection = tab
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if selection == tab {
                                Capsule()
                                    .fill(.white.opacity(0.18))
                                    .frame(width: 48, height: 32)
                                    .matchedGeometryEffect(id: "tabPill", in: tabNamespace)
                            }
                            if tab == .create {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [.vibrantPink, .vibrantPurple],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 44, height: 44)
                                        .shadow(color: .vibrantPink.opacity(0.55), radius: 10, y: 4)
                                    Image(systemName: tab.icon)
                                        .font(.system(size: 18, weight: .black))
                                        .foregroundStyle(.white)
                                }
                                .scaleEffect(selection == tab ? 1.1 : 1.0)
                                .animation(.spring(response: 0.35, dampingFraction: 0.6), value: selection)
                            } else {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 18, weight: selection == tab ? .black : .regular))
                                    .foregroundStyle(selection == tab ? .white : .white.opacity(0.5))
                                    .scaleEffect(selection == tab ? 1.15 : 1.0)
                                    .animation(.spring(response: 0.35, dampingFraction: 0.6), value: selection)
                            }
                        }
                        .frame(height: 36)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.25), radius: 24, y: 8)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

// MARK: - Geometric Card Background

struct GeometricCardBackground: View {
    var type: GraphicCardType
    var variant: GeometricVariant
    @State private var shimmer = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        type.background.opacity(0.92),
                        type.background.opacity(0.72)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                switch variant {
                case .disc:
                    Circle()
                        .fill(type.shape)
                        .frame(width: proxy.size.width * 0.74)
                        .offset(x: -proxy.size.width * 0.02, y: proxy.size.height * 0.06)
                    Circle()
                        .fill(type.background)
                        .frame(width: proxy.size.width * 0.18)
                        .offset(x: -proxy.size.width * 0.24, y: proxy.size.height * 0.24)
                case .donut:
                    ZStack {
                        Circle().fill(type.shape)
                        Circle().fill(type.background).frame(width: proxy.size.width * 0.30)
                    }
                    .frame(width: proxy.size.width * 0.78)
                    .offset(y: -proxy.size.height * 0.12)
                case .eclipse:
                    Circle()
                        .fill(type.shape)
                        .frame(width: proxy.size.width * 0.88)
                        .offset(x: proxy.size.width * 0.04, y: -proxy.size.height * 0.18)
                    Circle()
                        .fill(type.background)
                        .frame(width: proxy.size.width * 0.72)
                        .offset(x: proxy.size.width * 0.18, y: -proxy.size.height * 0.08)
                case .split:
                    Rectangle()
                        .fill(type.shape)
                        .frame(width: proxy.size.width, height: proxy.size.height * 0.46)
                        .offset(y: proxy.size.height * 0.27)
                    Circle()
                        .fill(type.shape.opacity(0.35))
                        .frame(width: proxy.size.width * 0.44)
                        .offset(x: proxy.size.width * 0.22, y: -proxy.size.height * 0.12)
                }

                // Shimmer sweep
                LinearGradient(
                    colors: [.clear, .white.opacity(0.07), .clear],
                    startPoint: UnitPoint(x: shimmer ? 1.5 : -0.5, y: 0),
                    endPoint: UnitPoint(x: shimmer ? 2.0 : 0.0, y: 1)
                )
                .onAppear {
                    withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: false)) {
                        shimmer = true
                    }
                }

                // Top highlight
                LinearGradient(
                    colors: [.white.opacity(0.18), .clear],
                    startPoint: .top,
                    endPoint: UnitPoint(x: 0.5, y: 0.4)
                )
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Post Card

struct PostCard: View {
    @EnvironmentObject private var app: AppViewModel
    var post: Post
    var compact: Bool = true
    var type: GraphicCardType = .red
    @State private var pressed = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            GeometricCardBackground(type: type, variant: .disc)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            VStack(alignment: .leading, spacing: compact ? 8 : 14) {
                HStack {
                    Text(post.isAnonymous ? "Anonymous" : post.author.displayName)
                        .font(.system(size: compact ? 12 : 14, weight: .black, design: .rounded))
                        .foregroundStyle(type.foreground.opacity(0.7))
                    Spacer()
                    StarRatingView(rating: post.rating, foreground: type.foreground)
                }
                if !post.hidesTitle {
                    Text(post.title)
                        .font(.system(size: compact ? 18 : 22, weight: .black, design: .rounded))
                        .foregroundStyle(type.foreground)
                        .lineLimit(compact ? 2 : 3)
                }
                if !compact {
                    Text(post.body)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(type.foreground.opacity(0.85))
                        .lineLimit(4)
                }
                HStack(spacing: 6) {
                    ForEach(post.tags.prefix(3), id: \.self) { tag in
                        Text("#\(tag)").posterBadge(type: type)
                    }
                    Spacer()
                    ReactionChipView(reactions: post.reactions.prefix(2).map { $0 }, foreground: type.foreground)
                }
            }
            .padding(compact ? 16 : 22)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: type.background.opacity(0.35), radius: 16, y: 8)
        .scaleEffect(pressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: pressed)
        .onLongPressGesture(minimumDuration: 0, pressing: { p in pressed = p }, perform: {})
    }
}

struct StarRatingView: View {
    var rating: Int
    var foreground: Color

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { i in
                Image(systemName: i <= rating ? "star.fill" : "star")
                    .font(.system(size: 10, weight: .black))
                    .foregroundStyle(foreground.opacity(i <= rating ? 1 : 0.3))
            }
        }
    }
}

struct ReactionChipView: View {
    var reactions: [Reaction]
    var foreground: Color

    var body: some View {
        HStack(spacing: 4) {
            ForEach(reactions) { r in
                Text("\(r.emoji) \(r.count)")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(foreground.opacity(0.8))
            }
        }
    }
}

// MARK: - Swipeable Card Stack

struct SwipeableCardStack: View {
    @Binding var posts: [Post]
    @State private var offsets: [UUID: CGSize] = [:]
    @State private var rotations: [UUID: Double] = [:]

    private let cardTypes: [GraphicCardType] = [.vibrantPink, .vibrantPurple, .vibrantBlue, .vibrantTeal, .red]

    var body: some View {
        ZStack {
            ForEach(Array(posts.prefix(5).enumerated().reversed()), id: \.element.id) { index, post in
                let type = cardTypes[index % cardTypes.count]
                let offset = offsets[post.id] ?? .zero
                let rotation = rotations[post.id] ?? Double(index) * -1.5

                PostCard(post: post, compact: true, type: type)
                    .frame(height: 200)
                    .offset(x: offset.width, y: offset.height + CGFloat(index) * -8)
                    .rotationEffect(.degrees(rotation + offset.width / 28))
                    .scaleEffect(1 - CGFloat(index) * 0.04)
                    .zIndex(Double(5 - index))
                    .gesture(
                        index == 0 ? DragGesture()
                            .onChanged { value in
                                withAnimation(.interactiveSpring(response: 0.28, dampingFraction: 0.86)) {
                                    offsets[post.id] = value.translation
                                }
                            }
                            .onEnded { value in
                                let threshold: CGFloat = 110
                                if abs(value.translation.width) > threshold {
                                    withAnimation(.spring(response: 0.42, dampingFraction: 0.7)) {
                                        offsets[post.id] = CGSize(
                                            width: value.translation.width > 0 ? 600 : -600,
                                            height: value.translation.height
                                        )
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
                                        withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                                            _ = posts.removeFirst()
                                        }
                                    }
                                } else {
                                    withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) {
                                        offsets[post.id] = .zero
                                    }
                                }
                            } : nil
                    )
            }
        }
        .frame(height: 240)
    }
}

// MARK: - Hot Right Now Strip

struct HotRightNowStrip: View {
    var posts: [Post]
    private let cardTypes: [GraphicCardType] = [.vibrantPink, .vibrantPurple, .vibrantOrange, .vibrantTeal, .vibrantBlue]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Hot Right Now", systemImage: "flame.fill")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(posts.enumerated()), id: \.element.id) { index, post in
                        MiniPostCard(post: post, type: cardTypes[index % cardTypes.count])
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }
}

struct MiniPostCard: View {
    var post: Post
    var type: GraphicCardType
    @State private var pressed = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GeometricCardBackground(type: type, variant: .eclipse)
            VStack(alignment: .leading, spacing: 4) {
                Spacer()
                Text(post.isAnonymous ? "Anon" : post.author.displayName)
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(type.foreground.opacity(0.65))
                if !post.hidesTitle {
                    Text(post.title)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(type.foreground)
                        .lineLimit(2)
                }
            }
            .padding(12)
        }
        .frame(width: 130, height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: type.background.opacity(0.4), radius: 12, y: 6)
        .scaleEffect(pressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.28, dampingFraction: 0.6), value: pressed)
        .onLongPressGesture(minimumDuration: 0, pressing: { p in pressed = p }, perform: {})
    }
}

// MARK: - Stat Tile

func StatTile(_ label: String, _ value: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
        Text(label)
            .font(.system(size: 11, weight: .black, design: .rounded))
            .foregroundStyle(.secondary)
        Text(value)
            .font(.system(size: 15, weight: .black, design: .rounded))
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(14)
    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    .overlay(
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(.white.opacity(0.15), lineWidth: 1)
    )
}

// MARK: - Reaction Picker

struct ReactionPickerView: View {
    var reactions: [Reaction]
    var compact: Bool = false

    var body: some View {
        HStack(spacing: compact ? 6 : 10) {
            ForEach(reactions.prefix(compact ? 2 : reactions.count)) { reaction in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    HStack(spacing: 3) {
                        Text(reaction.emoji).font(.system(size: compact ? 14 : 18))
                        Text("\(reaction.count)")
                            .font(.system(size: compact ? 10 : 12, weight: .black, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, compact ? 8 : 12)
                    .padding(.vertical, compact ? 6 : 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.2), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Comments View

struct CommentsView: View {
    var comments: [Comment]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Comments")
                .font(.system(size: 16, weight: .black, design: .rounded))
            ForEach(comments) { comment in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: comment.author.avatarSystemName)
                        .font(.system(size: 22))
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text(comment.author.displayName)
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundStyle(.secondary)
                        Text(comment.text)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                }
            }
        }
    }
}

// MARK: - Linked Post Chain

struct LinkedPostChainView: View {
    var posts: [Post]
    var duetPair: DuetPair? = nil

    var body: some View {
        if let pair = duetPair {
            VStack(alignment: .leading, spacing: 8) {
                Text("Duet")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(.secondary)
                PostCard(post: pair.original, compact: true, type: .vibrantPurple)
                    .frame(height: 160)
                Image(systemName: "arrow.down")
                    .font(.system(size: 13, weight: .black))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                PostCard(post: pair.response, compact: true, type: .vibrantPink)
                    .frame(height: 160)
            }
        } else if !posts.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Linked")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(.secondary)
                ForEach(posts) { post in
                    PostCard(post: post, compact: true, type: .vibrantBlue)
                        .frame(height: 160)
                }
            }
        }
    }
}

// MARK: - Ad Overlay

struct AdOverlayView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("One quick moment...")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                ProgressView().tint(.white)
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
    }
}

// MARK: - Profile Components

struct ProfileHeaderView: View {
    var user: User
    var stats: ProfileStats

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [.vibrantPink, .vibrantPurple],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 80, height: 80)
                Image(systemName: user.avatarSystemName)
                    .font(.system(size: 32, weight: .black))
                    .foregroundStyle(.white)
            }
            Text(user.isAnonymous ? "Anonymous" : user.displayName)
                .font(.system(size: 22, weight: .black, design: .rounded))
            if !user.isAnonymous {
                Text("@\(user.username)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 32) {
                StatPill(label: "Posts", value: "\(stats.totalPosts)")
                StatPill(label: "Followers", value: "\(user.followers)")
                StatPill(label: "Following", value: "\(user.following)")
            }
        }
    }
}

struct StatPill: View {
    var label: String
    var value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 17, weight: .black, design: .rounded))
            Text(label).font(.system(size: 11, weight: .semibold, design: .rounded)).foregroundStyle(.secondary)
        }
    }
}

