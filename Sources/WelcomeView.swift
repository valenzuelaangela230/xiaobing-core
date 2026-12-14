import SwiftUI

/// 激活成功后展示的欢迎页，短暂停留后进入主界面
struct WelcomeView: View {
    var onEnter: () -> Void

    @AppStorage("xb_license") private var license: String = ""

    @State private var appear = false
    @State private var ringPulse = false

    private let accent = Color(red: 0.24, green: 0.9, blue: 0.66)
    private let accent2 = Color(red: 0.29, green: 0.62, blue: 1)

    var body: some View {
        ZStack {
            Color(red: 0.027, green: 0.039, blue: 0.067).ignoresSafeArea()

            RadialGradient(colors: [accent.opacity(0.18), .clear],
                           center: .top, startRadius: 8, endRadius: 620)
                .ignoresSafeArea()
            RadialGradient(colors: [accent2.opacity(0.16), .clear],
                           center: .bottomTrailing, startRadius: 8, endRadius: 560)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .stroke(accent.opacity(0.28), lineWidth: 1.5)
                        .frame(width: 108, height: 108)
                        .scaleEffect(ringPulse ? 1.18 : 0.92)
                        .opacity(ringPulse ? 0 : 1)

                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient(colors: [accent, accent2],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 66, height: 66)
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(.system(size: 28, weight: .heavy))
                                .foregroundColor(Color(red: 0.02, green: 0.07, blue: 0.05))
                        )
                        .shadow(color: accent.opacity(0.35), radius: 22, y: 8)
                }

                Text("欢迎回来")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(.white)
                    .padding(.top, 22)

                Text("授权已生效，正在进入控制面板")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                    .padding(.top, 8)

                VStack(spacing: 8) {
                    infoRow(label: "卡密", value: license.isEmpty ? "—" : license)
                    infoRow(label: "有效期至", value: "2099-12-30")
                }
                .padding(.top, 26)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(red: 0.055, green: 0.075, blue: 0.11))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
                .padding(.top, 22)

                Button(action: onEnter) {
                    Text("进入")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundColor(Color(red: 0.02, green: 0.07, blue: 0.05))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(LinearGradient(colors: [accent, accent2],
                                                     startPoint: .leading, endPoint: .trailing))
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 26)
            }
            .padding(.horizontal, 24)
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : 12)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.45)) { appear = true }
            withAnimation(.easeOut(duration: 1.8).repeatForever(autoreverses: false)) {
                ringPulse = true
            }
            // 2 秒后自动进入主界面
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                onEnter()
            }
        }
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                .foregroundColor(.white.opacity(0.9))
        }
        .frame(width: 210)
    }
}

struct WelcomeView_Previews: PreviewProvider {
    static var previews: some View {
        WelcomeView(onEnter: {}).preferredColorScheme(.dark)
    }
}
