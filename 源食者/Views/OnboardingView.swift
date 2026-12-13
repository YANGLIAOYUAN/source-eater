import SwiftUI
import UIKit

struct OnboardingView: View {
    @EnvironmentObject private var store: FamilyStore
    @State private var mode: EntryMode = .landing

    enum EntryMode: Equatable {
        case landing
        case create
        case join
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    AppTheme.background,
                    AppTheme.raisedSurface
                ],
                startPoint: .top,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(AppTheme.accent.opacity(0.12))
                .frame(width: 330, height: 330)
                .blur(radius: 6)
                .offset(x: 170, y: -330)

            StripePattern()
                .stroke(AppTheme.red.opacity(0.05), lineWidth: 26)
                .rotationEffect(.degrees(-18))
                .ignoresSafeArea()

            switch mode {
            case .landing:
                landing
                    .transition(.opacity.combined(with: .move(edge: .leading)))
            case .create:
                CreateFamilyForm(mode: $mode)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .join:
                JoinFamilyForm(mode: $mode)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: mode)
    }

    private var landing: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer(minLength: 38)

                AppLogo(size: 82)

                KickerLabel(text: "FAMILY FOOD STUDIO")
                    .padding(.top, 20)

                Text("源食者")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                    .padding(.top, 5)

                Text("把一家人的口味，放进同一张餐桌")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
                    .padding(.top, 7)

                VStack(spacing: 15) {
                    FeatureRow(
                        symbol: "book.pages.fill",
                        title: "家庭菜谱簿",
                        description: "把拿手菜、做法和照片一起收好"
                    )
                    FeatureRow(
                        symbol: "hand.tap.fill",
                        title: "每餐一起点",
                        description: "早餐、午餐、晚餐都可以提前表达想吃什么"
                    )
                    FeatureRow(
                        symbol: "person.3.fill",
                        title: "一个数字邀请全家",
                        description: "用 6 位家庭码识别你们的小食堂"
                    )
                    FeatureRow(
                        symbol: "play.rectangle.fill",
                        title: "分享做菜视频",
                        description: "公开、仅家庭、仅自己，每一段内容都由你决定"
                    )
                }
                .padding(20)
                .cardSurface(padding: 6)
                .padding(.top, 34)

                VStack(spacing: 12) {
                    Button {
                        mode = .create
                    } label: {
                        Text("创建我们的家庭")
                    }
                    .buttonStyle(FilledCapsuleButtonStyle())

                    HStack(spacing: 12) {
                        Button("输入邀请码加入") {
                            mode = .join
                        }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(AppTheme.surface.opacity(0.88))
                        .clipShape(Capsule())

                        Button("先体验示例") {
                            store.loadDemo()
                        }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(AppTheme.greenSoft.opacity(0.8))
                        .clipShape(Capsule())
                    }
                    .foregroundStyle(AppTheme.ink)
                }
                .padding(.top, 28)
                .padding(.bottom, 28)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct FeatureRow: View {
    let symbol: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 42, height: 42)
                .background(AppTheme.accentSoft.opacity(0.56))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryInk)
            }

            Spacer()
        }
    }
}

private struct CreateFamilyForm: View {
    @EnvironmentObject private var store: FamilyStore
    @Binding var mode: OnboardingView.EntryMode

    @State private var familyName = "我们的小家"
    @State private var nickname = "我"
    @State private var emoji = "🧑🏻‍🍳"

    private let emojis = ["🧑🏻‍🍳", "👩🏻", "🧑🏻", "👨🏻", "🧒🏻", "👧🏻"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                FormHeader(
                    title: "创建家庭",
                    subtitle: "先给你们的家庭空间取个名字"
                ) {
                    mode = .landing
                }

                VStack(alignment: .leading, spacing: 18) {
                    LabeledTextField(
                        label: "家庭名称",
                        placeholder: "例如：我们的小家",
                        text: $familyName
                    )

                    LabeledTextField(
                        label: "你的称呼",
                        placeholder: "例如：爸爸、小雨",
                        text: $nickname
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        Text("选一个头像")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryInk)

                        HStack {
                            ForEach(emojis, id: \.self) { option in
                                Button {
                                    emoji = option
                                } label: {
                                    Text(option)
                                        .font(.system(size: 25))
                                        .frame(width: 46, height: 46)
                                        .background(
                                            emoji == option
                                                ? AppTheme.accentSoft
                                                : AppTheme.surface
                                        )
                                        .clipShape(Circle())
                                        .overlay {
                                            Circle()
                                                .stroke(
                                                    emoji == option ? AppTheme.accent : AppTheme.line,
                                                    lineWidth: emoji == option ? 2 : 1
                                                )
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .cardSurface()

                Text("创建后会自动生成 6 位家庭码。你可以在“家庭”页面邀请其他成员。")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryInk)
                    .lineSpacing(3)

                Button {
                    store.createFamily(
                        name: familyName,
                        nickname: nickname.isEmpty ? "我" : nickname,
                        emoji: emoji
                    )
                } label: {
                    Text("创建家庭空间")
                }
                .buttonStyle(FilledCapsuleButtonStyle())
                .disabled(nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)

                Spacer(minLength: 24)
            }
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct JoinFamilyForm: View {
    @EnvironmentObject private var store: FamilyStore
    @Binding var mode: OnboardingView.EntryMode

    @State private var code = ""
    @State private var nickname = "我"
    @State private var emoji = "👩🏻"

    private var isValid: Bool {
        code.count == 6 &&
        code.allSatisfy { $0.isNumber } &&
        !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                FormHeader(
                    title: "加入家庭",
                    subtitle: "输入家人分享给你的 6 位数字"
                ) {
                    mode = .landing
                }

                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 9) {
                        Text("家庭码")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryInk)

                        TextField("000000", text: $code)
                            .keyboardType(.numberPad)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .tracking(7)
                            .onChange(of: code) { _, newValue in
                                code = String(newValue.filter { $0.isNumber }.prefix(6))
                            }
                            .padding(.vertical, 10)
                    }

                    LabeledTextField(
                        label: "你的称呼",
                        placeholder: "家人怎么称呼你",
                        text: $nickname
                    )

                    HStack(spacing: 10) {
                        Text("头像")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryInk)

                        Spacer()

                        ForEach(["👩🏻", "🧑🏻", "🧒🏻", "👨🏻"], id: \.self) { option in
                            Button(option) {
                                emoji = option
                            }
                            .font(.system(size: 24))
                            .frame(width: 42, height: 42)
                            .background(
                                emoji == option ? AppTheme.accentSoft : AppTheme.background
                            )
                            .clipShape(Circle())
                        }
                    }
                }
                .cardSurface()

                Text("当前版本为本地 MVP：已经配置好云端同步后，家庭码可查询并加入真实共享家庭。现在继续会创建一个使用该邀请码的本地家庭空间，方便先体验完整流程。")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryInk)
                    .lineSpacing(3)

                Button {
                    store.joinFamily(code: code, nickname: nickname, emoji: emoji)
                } label: {
                    Text("加入家庭")
                }
                .buttonStyle(FilledCapsuleButtonStyle())
                .disabled(!isValid)
                .opacity(isValid ? 1 : 0.55)

                Spacer(minLength: 24)
            }
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct FormHeader: View {
    let title: String
    let subtitle: String
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .frame(width: 42, height: 42)
                    .background(AppTheme.surface)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 31, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryInk)
            }
        }
    }
}

private struct LabeledTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryInk)

            TextField(placeholder, text: $text)
                .font(.body.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(AppTheme.background.opacity(0.62))
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
    }
}
