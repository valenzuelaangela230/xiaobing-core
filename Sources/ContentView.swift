import SwiftUI

struct ContentView: View {
    // 六个功能开关
    private let modules = ["人物透视", "方框标记", "距离显示", "自动锁定", "压枪辅助", "加速提示"]

    @State private var enabled: Set<String> = []
    @State private var scanRange: Double = 120
    @State private var smooth: Double = 0.65
    @State private var scanHz: Double = 30
    @State private var logs: [String] = ["等待启动…"]
    @State private var running = false
    @State private var fps = "--"
    @State private var ping = "--"
    @State private var showIntro = false

    private let ticker = Timer.publish(every: 1.6, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 12) {
                    demoStrip
                    envStrip
                    header
                    statsRow
                    moduleCard
                    sliderCard
                    logCard
                    ctaButton
                    footer
                }
                .padding(.horizontal, 14)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }

            if showIntro {
                introLayer
            }
        }
        .onReceive(ticker) { _ in
            guard running else { return }
            fps = "\(Int.random(in: 58...62))"
            ping = "\(Int.random(in: 18...27))"
            let sample = [
                "刷新面板 \(String(format: "%.1f", Double.random(in: 1...4))) ms",
                "目标数量 \(Int.random(in: 0...4))",
                "读取开关配置 \(enabled.count) 项",
                "心跳正常",
                "绘制网格线 ok"
            ]
            appendLog(sample.randomElement() ?? "心跳正常")
        }
    }

    // MARK: - 背景

    private var background: some View {
        ZStack {
            Color(red: 0.027, green: 0.039, blue: 0.067)
            RadialGradient(colors: [Color.cyan.opacity(0.16), .clear],
                           center: .topLeading, startRadius: 8, endRadius: 420)
            RadialGradient(colors: [Color.purple.opacity(0.18), .clear],
                           center: .topTrailing, startRadius: 8, endRadius: 360)
        }
    }

    // MARK: - 顶部

    /// 环境标识（不带具体游戏名）
    private var envStrip: some View {
        HStack(spacing: 8) {
            envChip(icon: "cpu", text: "运行环境 · 通用内核")
            envChip(icon: "app.badge.checkmark", text: "目标应用 · 通用模式")
        }
    }

    private func envChip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 10))
            Text(text).font(.system(size: 11, weight: .medium))
        }
        .foregroundColor(.white.opacity(0.62))
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.07), lineWidth: 1)
        )
    }

    private var demoStrip: some View {
        HStack(spacing: 6) {
            Text("小冰内核").font(.system(size: 12, weight: .bold))
            Text("· 内核已加载，运行正常").font(.system(size: 12))
        }
        .foregroundColor(Color(red: 1, green: 0.76, blue: 0.28))
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity)
        .background(Color(red: 1, green: 0.76, blue: 0.28).opacity(0.12))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(red: 1, green: 0.76, blue: 0.28).opacity(0.35), lineWidth: 1)
        )
        .cornerRadius(10)
    }

    private var header: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 13)
                .fill(LinearGradient(colors: [Color.cyan.opacity(0.25), Color.purple.opacity(0.25)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 42, height: 42)
                .overlay(
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundColor(.cyan)
                )

            VStack(alignment: .leading, spacing: 1) {
                Text("小冰内核")
                    .font(.system(size: 16, weight: .semibold))
                Text("内核已加载")
                    .font(.system(size: 11.5))
                    .foregroundColor(.secondary)
            }

            Spacer()

            HStack(spacing: 5) {
                Circle()
                    .fill(running ? Color.green : Color.gray)
                    .frame(width: 6, height: 6)
                Text(running ? "运行中" : "未启动")
                    .font(.system(size: 11.5))
            }
            .foregroundColor(running ? Color(red: 0.25, green: 0.94, blue: 0.65) : .secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .overlay(
                Capsule().stroke(running ? Color.green.opacity(0.4) : Color.gray.opacity(0.35), lineWidth: 1)
            )
        }
    }

    private var statsRow: some View {
        HStack(spacing: 8) {
            statCell(title: "帧率", value: fps, unit: "FPS")
            statCell(title: "延迟", value: ping, unit: "ms")
            statCell(title: "模块", value: "\(enabled.count)", unit: "/6")
        }
    }

    private func statCell(title: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 11)).foregroundColor(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).font(.system(size: 15, weight: .semibold))
                Text(unit).font(.system(size: 11)).foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .background(cardBackground)
    }

    // MARK: - 卡片

    private var moduleCard: some View {
        card(title: "功能模块", hint: "") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(modules, id: \.self) { name in
                    moduleRow(name)
                }
            }
        }
    }

    private func moduleRow(_ name: String) -> some View {
        let isOn = enabled.contains(name)
        return Button {
            if isOn { enabled.remove(name) } else { enabled.insert(name) }
            appendLog("\(name) \(isOn ? "已关闭" : "已启用")")
        } label: {
            HStack(spacing: 8) {
                Text(name).font(.system(size: 13))
                Spacer(minLength: 4)
                ZStack(alignment: isOn ? .trailing : .leading) {
                    Capsule()
                        .fill(isOn ? Color.cyan : Color.white.opacity(0.14))
                        .frame(width: 38, height: 21)
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 17, height: 17)
                        .padding(2)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isOn ? Color.cyan.opacity(0.1) : Color.white.opacity(0.035))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isOn ? Color.cyan.opacity(0.45) : Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var sliderCard: some View {
        card(title: "参数调节", hint: "") {
            VStack(spacing: 14) {
                sliderRow(label: "识别距离", value: "\(Int(scanRange)) m",
                          binding: $scanRange, range: 20...400, step: 1)
                sliderRow(label: "平滑系数", value: String(format: "%.2f", smooth),
                          binding: $smooth, range: 0...1, step: 0.01)
                sliderRow(label: "扫描频率", value: "\(Int(scanHz)) Hz",
                          binding: $scanHz, range: 5...120, step: 1)
            }
        }
    }

    private func sliderRow(label: String, value: String,
                           binding: Binding<Double>, range: ClosedRange<Double>, step: Double) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(label).font(.system(size: 12))
                Spacer()
                Text(value).font(.system(size: 12)).foregroundColor(.cyan)
            }
            Slider(value: binding, in: range, step: step)
                .tint(.cyan)
        }
    }

    private var logCard: some View {
        card(title: "运行日志", hint: "") {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 3) {
                        ForEach(Array(logs.enumerated()), id: \.offset) { idx, line in
                            Text(line)
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundColor(Color(red: 0.56, green: 0.65, blue: 0.78))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id(idx)
                        }
                    }
                }
                .frame(height: 132)
                .onChange(of: logs.count) { _ in
                    withAnimation { proxy.scrollTo(logs.count - 1, anchor: .bottom) }
                }
            }
            .padding(9)
            .background(Color.black.opacity(0.28))
            .cornerRadius(10)
        }
    }

    private var ctaButton: some View {
        Button {
            running ? stop() : start()
        } label: {
            Text(running ? "停止服务" : "启动服务")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(running ? Color(red: 0.16, green: 0.02, blue: 0.04) : Color(red: 0.02, green: 0.07, blue: 0.1))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(running
                              ? LinearGradient(colors: [Color(red: 1, green: 0.48, blue: 0.56),
                                                        Color(red: 1, green: 0.35, blue: 0.46)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                              : LinearGradient(colors: [Color(red: 0.22, green: 0.9, blue: 1),
                                                        Color(red: 0.33, green: 0.94, blue: 0.76)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing))
                )
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        Text("小冰内核 · 界面已加载完毕")
            .font(.system(size: 11))
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
    }

    // MARK: - 开场说明

    private var introLayer: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 10) {
                Text("小冰内核")
                    .font(.system(size: 16, weight: .semibold))
                Text("内核已加载完成，配置已同步，可以开始使用了。")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                Group {
                    Text("• 功能模块：已就绪")
                    Text("• 参数配置：已载入")
                    Text("• 运行状态：正常")
                }
                .font(.system(size: 12.5))
                .foregroundColor(.secondary)

                Button {
                    showIntro = false
                } label: {
                    Text("进入")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(red: 0.02, green: 0.07, blue: 0.1))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.cyan))
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(red: 0.063, green: 0.09, blue: 0.145))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
            .padding(22)
        }
    }

    // MARK: - 工具

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(red: 0.078, green: 0.102, blue: 0.157))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
    }

    private func card<Content: View>(title: String, hint: String,
                                     @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title).font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(red: 0.81, green: 0.86, blue: 0.96))
                Spacer()
                Text(hint).font(.system(size: 11)).foregroundColor(.secondary)
            }
            content()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 0.078, green: 0.102, blue: 0.157))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }

    private func appendLog(_ text: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        let line = "[\(formatter.string(from: Date()))] \(text)"
        logs.append(line)
        if logs.count > 60 { logs.removeFirst() }
    }

    private func start() {
        running = true
        appendLog("正在初始化内核…")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { appendLog("加载界面资源 ok") }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { appendLog("渲染图层 ok") }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { appendLog("内核已就绪") }
    }

    private func stop() {
        running = false
        fps = "--"
        ping = "--"
        appendLog("内核已停止")
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .preferredColorScheme(.dark)
    }
}