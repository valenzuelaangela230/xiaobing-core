import SwiftUI

struct ActivationView: View {
    @AppStorage("xb_license") private var license: String = ""

    private let validCodes: [String] = [
        "XB-2026-0001",
        "XB-2026-0002",
        "XB-2026-0003",
        "XB-2026-0004",
        "XB-2026-0005"
    ]

    /// 授权有效期
    private let expireDate = "2099-12-30"

    @State private var input: String = ""
    @State private var message: String = "未激活的设备无法进入主界面"
    @State private var isError: Bool = false
    @State private var shakeOffset: CGFloat = 0

    var body: some View {
        ZStack {
            Color(red: 0.027, green: 0.039, blue: 0.067).ignoresSafeArea()

            RadialGradient(colors: [Color.green.opacity(0.16), .clear],
                           center: .topLeading, startRadius: 8, endRadius: 520)
                .ignoresSafeArea()
            RadialGradient(colors: [Color.blue.opacity(0.16), .clear],
                           center: .bottomTrailing, startRadius: 8, endRadius: 520)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: [Color(red: 0.24, green: 0.9, blue: 0.66),
                                                  Color(red: 0.29, green: 0.62, blue: 1)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 58, height: 58)
                    .overlay(
                        Text("G")
                            .font(.system(size: 26, weight: .heavy))
                            .foregroundColor(Color(red: 0.02, green: 0.07, blue: 0.05))
                    )
                    .shadow(color: Color.green.opacity(0.3), radius: 18, y: 8)

                Text("小冰内核")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 14)

                Text("请输入卡密以激活本机")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .padding(.top, 6)

                HStack(spacing: 6) {
                    Image(systemName: "clock.badge.checkmark")
                        .font(.system(size: 10.5))
                    Text("有效期至 \(expireDate)")
                        .font(.system(size: 11.5, weight: .medium))
                }
                .foregroundColor(Color(red: 0.24, green: 0.9, blue: 0.66).opacity(0.9))
                .padding(.top, 8)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(red: 0.24, green: 0.9, blue: 0.66).opacity(0.1))
                )

                TextField("XB-XXXX-XXXX", text: $input)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled(true)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 16, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(red: 0.043, green: 0.063, blue: 0.09))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .padding(.top, 20)

                Button(action: activate) {
                    Text("激活")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundColor(Color(red: 0.02, green: 0.07, blue: 0.05))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(LinearGradient(colors: [Color(red: 0.24, green: 0.9, blue: 0.66),
                                                              Color(red: 0.15, green: 0.78, blue: 1)],
                                                     startPoint: .leading, endPoint: .trailing))
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 12)

                Text(message)
                    .font(.system(size: 12))
                    .foregroundColor(isError ? Color(red: 1, green: 0.48, blue: 0.48) : .gray)
                    .multilineTextAlignment(.center)
                    .padding(.top, 14)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 30)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.055, green: 0.075, blue: 0.11))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.green.opacity(0.22), lineWidth: 1)
            )
            .padding(.horizontal, 24)
            .offset(x: shakeOffset)
        }
    }

    private func activate() {
        let code = input.uppercased().replacingOccurrences(of: " ", with: "")
        if code.isEmpty {
            message = "请输入卡密"
            isError = true
            shake()
            return
        }
        if validCodes.contains(code) {
            message = "激活成功"
            isError = false
            license = code
        } else {
            message = "卡密无效或已过期，请核对后重试"
            isError = true
            shake()
        }
    }

    private func shake() {
        withAnimation(.easeInOut(duration: 0.06)) { shakeOffset = -7 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
            withAnimation(.easeInOut(duration: 0.06)) { shakeOffset = 6 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13) {
            withAnimation(.easeInOut(duration: 0.06)) { shakeOffset = -3 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.06)) { shakeOffset = 0 }
        }
    }
}

struct ActivationView_Previews: PreviewProvider {
    static var previews: some View {
        ActivationView().preferredColorScheme(.dark)
    }
}