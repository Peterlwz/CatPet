import SwiftUI

// MARK: - Bubble style constants

struct BubbleStyle {
    static let background = Color(red: 1.0, green: 0.97, blue: 0.95)       // #FFF8F2
    static let text = Color(red: 0.18, green: 0.16, blue: 0.15)           // #2F2A26
    static let border = Color(red: 0.85, green: 0.78, blue: 0.72)         // #D8C8B8
    static let cornerRadius: CGFloat = 16
    static let borderWidth: CGFloat = 1.5
    static let fontSize: CGFloat = 15
    static let font = Font.system(size: 15, weight: .medium)
    static let lineSpacing: CGFloat = 4
    static let hPadding: CGFloat = 14
    static let vPadding: CGFloat = 10
    static let maxWidth: CGFloat = 220
    static let shadowRadius: CGFloat = 10
    static let shadowOpacity: Double = 0.15
    static let shadowY: CGFloat = 3
}

// MARK: - Speech bubble

struct SpeechBubbleView: View {
    let text: String

    var body: some View {
        VStack(spacing: 0) {
            Text(text)
                .font(BubbleStyle.font)
                .foregroundColor(BubbleStyle.text)
                .multilineTextAlignment(.center)
                .lineSpacing(BubbleStyle.lineSpacing)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, BubbleStyle.hPadding)
                .padding(.vertical, BubbleStyle.vPadding)
                .background(
                    RoundedRectangle(cornerRadius: BubbleStyle.cornerRadius)
                        .fill(BubbleStyle.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: BubbleStyle.cornerRadius)
                                .stroke(BubbleStyle.border, lineWidth: BubbleStyle.borderWidth)
                        )
                        .shadow(color: Color.black.opacity(BubbleStyle.shadowOpacity),
                                radius: BubbleStyle.shadowRadius, y: BubbleStyle.shadowY)
                )

            BubbleTriangle()
                .fill(BubbleStyle.background)
                .frame(width: 14, height: 10)
                .overlay(
                    BubbleTriangle()
                        .stroke(BubbleStyle.border, lineWidth: BubbleStyle.borderWidth)
                        .frame(width: 14, height: 10)
                )
                .offset(y: -1)
        }
        .frame(maxWidth: BubbleStyle.maxWidth)
        .padding(.horizontal, 8)
        .allowsHitTesting(false)
    }
}

// MARK: - Bubble tail triangle

struct BubbleTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX - 7, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.midX + 7, y: rect.minY))
            p.closeSubpath()
        }
    }
}
