import SwiftUI

struct DartKeyboard: View {
    let isDisabled: Bool
    let onDart: (DartThrow) -> Void

    @State private var selectedMultiplier: Multiplier = .single

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)
    private let numbers = Array(1...20)

    var body: some View {
        VStack(spacing: 10) {
            MultiplierPicker(selected: $selectedMultiplier)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(numbers, id: \.self) { n in
                    NumberButton(number: n, multiplier: selectedMultiplier) {
                        onDart(DartThrow(multiplier: selectedMultiplier, segment: n))
                    }
                }
            }

            HStack(spacing: 8) {
                SpecialDartButton(title: "BULL", value: "25", style: .bull) {
                    onDart(DartThrow(multiplier: .single, segment: 25))
                }
                SpecialDartButton(title: "BULL'S EYE", value: "50", style: .bullseye) {
                    onDart(DartThrow(multiplier: .single, segment: 50))
                }
                SpecialDartButton(title: "MISS", value: "0", style: .miss) {
                    onDart(DartThrow(multiplier: .single, segment: 0))
                }
            }
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.38 : 1)
        .animation(.easeInOut(duration: 0.18), value: isDisabled)
    }
}

// MARK: - Multiplier Picker

struct MultiplierPicker: View {
    @Binding var selected: Multiplier

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Multiplier.allCases, id: \.self) { mult in
                Button {
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.75)) {
                        selected = mult
                    }
                } label: {
                    VStack(spacing: 2) {
                        Text("×\(mult.rawValue)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(
                                selected == mult ? .black.opacity(0.45) : .white.opacity(0.28)
                            )
                        Text(mult.fullLabel)
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(selected == mult ? .black : .white.opacity(0.65))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(selected == mult ? Color.dartAccent : Color.clear)
                }
                .buttonStyle(.plain)
            }
        }
        .background(Color.dartSurface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Number Button

struct NumberButton: View {
    let number: Int
    let multiplier: Multiplier
    let action: () -> Void

    var label: String {
        switch multiplier {
        case .single: return "\(number)"
        case .double: return "D\(number)"
        case .triple: return "T\(number)"
        }
    }

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: multiplier == .single ? 18 : 14, weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.dartSurface)
                .clipShape(RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(DartButtonStyle())
    }
}

// MARK: - Special Dart Button

enum SpecialButtonStyle {
    case bull, bullseye, miss
}

struct SpecialDartButton: View {
    let title: String
    let value: String
    let style: SpecialButtonStyle
    let action: () -> Void

    private var bg: Color {
        switch style {
        case .bull: return Color(red: 0.1, green: 0.28, blue: 0.15)
        case .bullseye: return Color(red: 0.14, green: 0.36, blue: 0.2)
        case .miss: return Color.dartSurface
        }
    }

    private var borderColor: Color {
        switch style {
        case .bull, .bullseye: return Color.dartAccent.opacity(0.22)
        case .miss: return .clear
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(style == .miss ? .white.opacity(0.5) : .white.opacity(0.85))
                Text(value)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(bg)
            .clipShape(RoundedRectangle(cornerRadius: 11))
            .overlay(
                RoundedRectangle(cornerRadius: 11)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(DartButtonStyle())
    }
}

// MARK: - Button Style

struct DartButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.91 : 1.0)
            .animation(.spring(response: 0.14, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        Color.dartBg.ignoresSafeArea()
        DartKeyboard(isDisabled: false) { _ in }
            .padding(16)
    }
}
