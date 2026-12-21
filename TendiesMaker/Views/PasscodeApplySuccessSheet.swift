import SwiftUI

/// Success acknowledgement only. This view does not restart or power off the device.
struct PasscodeApplySuccessSheet: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ScrollView {
            VStack(spacing: 17) {
                HStack(spacing: 9) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.blue).font(.system(size: 24))
                    Text("Тема применена").font(.system(size: 25, weight: .bold))
                }.padding(.top, 27).accessibilityAddTraits(.isHeader)
                Text("Открой меню выключения")
                    .font(.system(size: 18, weight: .semibold))
                    .multilineTextAlignment(.center)
                Text("Удерживай боковую кнопку и громкость + до появления ползунков. Затем отпусти кнопки.")
                    .font(.system(size: 16)).multilineTextAlignment(.center)
                    .foregroundStyle(Color(white: 0.3)).fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 12)
                PasscodePhoneButtonsDiagram().frame(height: 285)
                    .accessibilityLabel("iPhone с Face ID. Удерживай верхнюю кнопку громкости слева и боковую кнопку справа. Отпусти обе при появлении ползунков.")
            }.padding(.horizontal, 24)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button { dismiss() } label: {
                Text("ОК").font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.black).frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(.white.opacity(0.9), in: Capsule())
                    .overlay(Capsule().strokeBorder(.black.opacity(0.06), lineWidth: 1))
                    .shadow(color: .black.opacity(0.09), radius: 12, y: 4)
            }.buttonStyle(.plain).padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 20)
                .background(Color(white: 0.95))
        }
        .background(LinearGradient(colors: [Color.white, Color(white: 0.94)], startPoint: .top, endPoint: .bottom))
        .foregroundStyle(.black)
        .preferredColorScheme(.light)
        .presentationDetents([.height(620), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(30)
    }
}

/// Vector artwork remains sharp at every display scale; the highlighted left
/// button is volume-up, below the separate action/silent control.
private struct PasscodePhoneButtonsDiagram: View {
    var body: some View {
        GeometryReader { geo in
            let width: CGFloat = min(148, geo.size.width * 0.43)
            let height: CGFloat = 265
            let left = (geo.size.width - width) / 2
            ZStack(alignment: .topLeading) {
                phone(width: width, height: height)
                    .frame(width: width, height: height).offset(x: left, y: 8)
                Capsule().fill(Color.blue).frame(width: 5, height: 29)
                    .shadow(color: .cyan.opacity(0.6), radius: 6)
                    .offset(x: left - 3, y: 83)
                Capsule().fill(Color.blue).frame(width: 5, height: 43)
                    .shadow(color: .cyan.opacity(0.6), radius: 6)
                    .offset(x: left + width - 2, y: 111)
                callout("Громкость +")
                    .frame(width: max(72, left - 9)).position(x: left / 2 - 3, y: 59)
                callout("Боковая\nкнопка")
                    .frame(width: max(72, left - 9)).position(x: left + width + left / 2 + 3, y: 95)
                Path { path in
                    let a = CGPoint(x: left * 0.65, y: 78)
                    let b = CGPoint(x: left - 5, y: 97)
                    path.move(to: a); path.addLine(to: b)
                    path.move(to: CGPoint(x: b.x - 7, y: b.y - 1)); path.addLine(to: b)
                    path.addLine(to: CGPoint(x: b.x - 2, y: b.y - 7))
                    let c = CGPoint(x: left + width + left * 0.45, y: 119)
                    let d = CGPoint(x: left + width + 5, y: 135)
                    path.move(to: c); path.addLine(to: d)
                    path.move(to: CGPoint(x: d.x + 7, y: d.y)); path.addLine(to: d)
                    path.addLine(to: CGPoint(x: d.x + 3, y: d.y - 7))
                }.stroke(Color.blue, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }.accessibilityElement(children: .ignore)
    }

    private func callout(_ text: String) -> some View {
        Text(text).font(.system(size: 11, weight: .semibold)).multilineTextAlignment(.center)
            .foregroundStyle(Color(white: 0.12)).padding(.horizontal, 7).padding(.vertical, 7)
            .background(.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Color.blue.opacity(0.5), lineWidth: 1))
    }

    private func phone(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30).fill(LinearGradient(colors: [.white, Color(white: 0.35), Color(white: 0.85)], startPoint: .topLeading, endPoint: .bottomTrailing))
            RoundedRectangle(cornerRadius: 27).fill(.black).padding(3)
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(colors: [Color(red: 0.10, green: 0.10, blue: 0.18), Color(red: 0.25, green: 0.23, blue: 0.6), Color(red: 0.50, green: 0.46, blue: 0.85), Color(red: 0.13, green: 0.2, blue: 0.45)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .padding(6)
            VStack(spacing: 0) {
                Capsule().fill(.black).frame(width: width * 0.39, height: 13).padding(.top, 12)
                Text("09:41").font(.system(size: 28, weight: .light)).foregroundStyle(.white.opacity(0.9)).padding(.top, 36)
                Spacer()
                Capsule().fill(.white.opacity(0.7)).frame(width: 48, height: 3).padding(.bottom, 14)
            }
            VStack(spacing: 13) {
                Capsule().fill(Color(white: 0.55)).frame(width: 3, height: 13)
                Spacer().frame(height: 30)
                Capsule().fill(Color(white: 0.55)).frame(width: 3, height: 26)
            }.frame(width: 3, height: 95).position(x: 0, y: 72)
        }.frame(width: width, height: height)
            .shadow(color: .black.opacity(0.14), radius: 12, y: 7)
    }
}
