import SwiftUI
import UIKit

struct ContentView: View {
    @State private var selectedKey = 5
    @State private var score = 0
    @State private var isCelebrating = false

    private let topKeys = [1, 2, 3, 4]
    private let middleKeys = [5, 6, 7, 8]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.06, blue: 0.11), Color(red: 0.10, green: 0.13, blue: 0.22)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                GameHeader(score: score)
                CharacterStage(position: selectedKey, isCelebrating: isCelebrating)
                ControlPad(
                    topKeys: topKeys,
                    middleKeys: middleKeys,
                    selectedKey: selectedKey,
                    onTap: handleTap
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }

    private func handleTap(_ key: Int) {
        Haptics.tap()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.62)) {
            selectedKey = key
            score += 1
            isCelebrating = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
            withAnimation(.easeOut(duration: 0.18)) {
                isCelebrating = false
            }
        }
    }
}

private struct GameHeader: View {
    let score: Int

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("KEYBOARD QUEST")
                    .font(.caption.weight(.bold))
                    .tracking(2)
                    .foregroundStyle(.cyan)
                Text("Tap to move")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
            }
            Spacer()
            VStack(spacing: 1) {
                Text("SCORE")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                Text("\(score)")
                    .font(.title2.monospacedDigit().weight(.bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(.white.opacity(0.08), in: Capsule())
        }
    }
}

private struct CharacterStage: View {
    let position: Int
    let isCelebrating: Bool

    var body: some View {
        GeometryReader { proxy in
            let progress = CGFloat(position - 1) / 7
            let characterX = 36 + progress * (proxy.size.width - 72)

            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.16, green: 0.20, blue: 0.31), Color(red: 0.08, green: 0.10, blue: 0.17)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(.white.opacity(0.14), lineWidth: 1)
                    }

                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { index in
                        VStack(spacing: 5) {
                            Circle()
                                .fill(index + 1 == position ? Color.cyan : .white.opacity(0.18))
                                .frame(width: 7, height: 7)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(.white.opacity(0.10))
                                .frame(width: 2, height: 20)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 25)
                .padding(.bottom, 15)

                Text("🤖")
                    .font(.system(size: 48))
                    .shadow(color: .cyan.opacity(0.45), radius: 10)
                    .scaleEffect(isCelebrating ? 1.18 : 1)
                    .rotationEffect(.degrees(isCelebrating ? -8 : 0))
                    .position(x: characterX, y: 46)
                    .animation(.spring(response: 0.35, dampingFraction: 0.58), value: position)
                    .animation(.spring(response: 0.22, dampingFraction: 0.45), value: isCelebrating)
            }
        }
        .frame(height: 142)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Character is on key \(position)")
    }
}

private struct ControlPad: View {
    let topKeys: [Int]
    let middleKeys: [Int]
    let selectedKey: Int
    let onTap: (Int) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 11), count: 4)

    var body: some View {
        VStack(spacing: 11) {
            LazyVGrid(columns: columns, spacing: 11) {
                ForEach(topKeys, id: \.self) { key in
                    KeyCap(label: "\(key)", icon: nil, isSelected: selectedKey == key) { onTap(key) }
                }
                ForEach(middleKeys, id: \.self) { key in
                    KeyCap(label: "\(key)", icon: nil, isSelected: selectedKey == key) { onTap(key) }
                }
                KeyCap(label: "Boost", icon: "bolt.fill", isSelected: false) { onTap(1) }
                KeyCap(label: "Ready", icon: "checkmark", isSelected: false) { onTap(3) }
                KeyCap(label: "Reset", icon: "xmark", isSelected: false) { onTap(5) }
                KeyCap(label: "Next", icon: "arrow.right", isSelected: false) { onTap(8) }
            }

            HStack(spacing: 11) {
                KeyCap(label: "Speak", icon: "mic.fill", isSelected: false, wide: true) { onTap(4) }
                KeyCap(label: "Dash", icon: "forward.fill", isSelected: false) { onTap(7) }
            }
        }
        .padding(17)
        .background(ControlPadMaterial())
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .shadow(color: .black.opacity(0.35), radius: 22, y: 14)
    }
}

private struct ControlPadMaterial: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 34, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color(red: 0.28, green: 0.31, blue: 0.38), Color(red: 0.13, green: 0.15, blue: 0.20)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
}

private struct KeyCap: View {
    let label: String
    let icon: String?
    let isSelected: Bool
    var wide = false
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 7) {
                if let icon {
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                }
                Text(label)
                    .font(icon == nil ? .title3.monospacedDigit().weight(.bold) : .caption.weight(.bold))
            }
            .foregroundStyle(isSelected ? Color(red: 0.07, green: 0.18, blue: 0.23) : .white.opacity(0.9))
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(keySurface)
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? Color.cyan.opacity(0.7) : .white.opacity(0.34), lineWidth: isSelected ? 2 : 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(isPressed ? 0.12 : 0.35), radius: isPressed ? 2 : 5, y: isPressed ? 1 : 5)
            .scaleEffect(isPressed ? 0.94 : 1)
            .offset(y: isPressed ? 4 : 0)
            .animation(.easeOut(duration: 0.10), value: isPressed)
        }
        .buttonStyle(KeyCapPressStyle(isPressed: $isPressed))
        .frame(maxWidth: wide ? .infinity : nil)
        .accessibilityLabel(label)
    }

    private var keySurface: some ShapeStyle {
        LinearGradient(
            colors: isSelected
                ? [Color(red: 0.76, green: 0.98, blue: 1), Color(red: 0.27, green: 0.78, blue: 0.88)]
                : [Color(red: 0.87, green: 0.90, blue: 0.94), Color(red: 0.40, green: 0.44, blue: 0.52)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct KeyCapPressStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, pressed in
                isPressed = pressed
            }
    }
}

private enum Haptics {
    static func tap() {
        let feedback = UIImpactFeedbackGenerator(style: .medium)
        feedback.prepare()
        feedback.impactOccurred(intensity: 0.85)
    }
}

#Preview {
    ContentView()
}
