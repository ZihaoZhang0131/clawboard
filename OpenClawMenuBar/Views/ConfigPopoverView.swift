import SwiftUI

// MARK: - 科技风配色
struct TechColors {
    static let backgroundDark = Color(red: 0.08, green: 0.08, blue: 0.12)
    static let backgroundCard = Color(red: 0.1, green: 0.1, blue: 0.16)
    static let accentCyan = Color(red: 0.0, green: 0.8, blue: 0.9)
    static let accentPurple = Color(red: 0.6, green: 0.3, blue: 0.9)
    static let accentGreen = Color(red: 0.2, green: 0.9, blue: 0.5)
    static let accentOrange = Color(red: 1.0, green: 0.6, blue: 0.0)
    static let textPrimary = Color.white.opacity(0.9)
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.4)
    static let borderGlow = Color(red: 0.0, green: 0.7, blue: 0.8).opacity(0.3)
}

struct ConfigPopoverView: View {
    @ObservedObject var configReader: ConfigReader
    @State private var cronJobsExpanded = false
    @State private var skillsExpanded = false

    var body: some View {
        ZStack {
            // 深色渐变背景
            LinearGradient(
                colors: [TechColors.backgroundDark, Color(red: 0.05, green: 0.05, blue: 0.1)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Header
                headerView

                Divider()
                    .background(TechColors.borderGlow)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // 用户信息
                        if let user = configReader.config.user {
                            TechCard(icon: "👤", title: "用户信息", accentColor: TechColors.accentCyan) {
                                VStack(alignment: .leading, spacing: 8) {
                                    InfoRow(label: "名字", value: user.name)
                                    InfoRow(label: "称呼", value: user.callName)
                                    InfoRow(label: "时区", value: user.timezone)
                                    if !user.notes.isEmpty {
                                        InfoRow(label: "备注", value: user.notes, isMultiLine: true)
                                    }
                                }
                            }
                        }

                        // 身份信息
                        if let identity = configReader.config.identity {
                            TechCard(icon: "🎭", title: "AI 身份", accentColor: TechColors.accentPurple) {
                                VStack(alignment: .leading, spacing: 8) {
                                    InfoRow(label: "名字", value: identity.name)
                                    InfoRow(label: "风格", value: identity.vibe)
                                    InfoRow(label: "Emoji", value: identity.emoji)
                                }
                            }
                        }

                        // 记忆
                        if let memory = configReader.config.memory {
                            TechCard(icon: "🧠", title: "记忆系统", accentColor: TechColors.accentGreen) {
                                VStack(alignment: .leading, spacing: 8) {
                                    InfoRow(label: "长期记忆", value: memory.longTermFile)
                                    if !memory.todayFile.isEmpty {
                                        InfoRow(label: "今日记忆", value: memory.todayFile)
                                    }
                                    InfoRow(label: "记忆文件数", value: "\(memory.totalFiles) 个")
                                }
                            }
                        }

                        // 定时任务 - 显示前3个 + 展开
                        if let cron = configReader.config.cronJobs, cron.totalJobs > 0 {
                            TechCard(icon: "⏰", title: "定时任务", accentColor: TechColors.accentOrange) {
                                VStack(alignment: .leading, spacing: 10) {
                                    let displayJobs = cronJobsExpanded ? cron.jobs : Array(cron.jobs.prefix(3))

                                    ForEach(displayJobs) { job in
                                        CronJobRow(job: job)
                                    }

                                    if cron.totalJobs > 3 {
                                        Button(action: {
                                            cronJobsExpanded.toggle()
                                        }) {
                                            HStack {
                                                Image(systemName: cronJobsExpanded ? "chevron.up" : "chevron.down")
                                                Text(cronJobsExpanded ? "收起" : "展开全部 \(cron.totalJobs) 个")
                                            }
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(TechColors.accentOrange.opacity(0.8))
                                            .padding(.top, 4)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        } else {
                            TechCard(icon: "⏰", title: "定时任务", accentColor: TechColors.accentOrange) {
                                Text("暂无定时任务")
                                    .font(.system(size: 12))
                                    .foregroundColor(TechColors.textTertiary)
                            }
                        }

                        // Gateway
                        if let gateway = configReader.config.gateway {
                            TechCard(icon: "🌐", title: "Gateway", accentColor: TechColors.accentCyan) {
                                VStack(alignment: .leading, spacing: 8) {
                                    InfoRow(label: "端口", value: "\(gateway.port)")
                                    InfoRow(label: "模式", value: gateway.mode)
                                    InfoRow(label: "Token", value: gateway.tokenPreview)
                                    InfoRow(label: "禁止命令", value: "\(gateway.deniedCommands) 个")
                                }
                            }
                        }

                        // 渠道
                        if let channels = configReader.config.channels {
                            TechCard(icon: "📱", title: "通信渠道", accentColor: TechColors.accentPurple) {
                                VStack(alignment: .leading, spacing: 10) {
                                    ChannelRow(
                                        name: "iMessage",
                                        status: channels.imessage?.enabled == true ? "enabled" : "disabled"
                                    )
                                    if let telegram = channels.telegram {
                                        ChannelRow(
                                            name: "Telegram",
                                            status: telegram.status
                                        )
                                    }
                                }
                            }
                        }

                        // 模型
                        if let models = configReader.config.models {
                            TechCard(icon: "🤖", title: "模型配置", accentColor: TechColors.accentGreen) {
                                VStack(alignment: .leading, spacing: 8) {
                                    InfoRow(label: "默认", value: models.defaultModel)
                                    InfoRow(label: "可用模型", value: models.availableModels.joined(separator: ", "))
                                }
                            }
                        }

                        // 技能 - 显示前3个 + 展开
                        if !configReader.config.skills.isEmpty {
                            TechCard(icon: "🛠️", title: "技能库", accentColor: TechColors.accentOrange) {
                                VStack(alignment: .leading, spacing: 10) {
                                    let displaySkills = skillsExpanded ? configReader.config.skills : Array(configReader.config.skills.prefix(3))

                                    ForEach(displaySkills) { skill in
                                        SkillRow(skill: skill)
                                    }

                                    if configReader.config.skills.count > 3 {
                                        Button(action: {
                                            skillsExpanded.toggle()
                                        }) {
                                            HStack {
                                                Image(systemName: skillsExpanded ? "chevron.up" : "chevron.down")
                                                Text(skillsExpanded ? "收起" : "展开全部 \(configReader.config.skills.count) 个")
                                            }
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(TechColors.accentOrange.opacity(0.8))
                                            .padding(.top, 4)
                                        }
                                        .buttonStyle(.plain)
                                    }

                                    // 查看全部技能按钮
                                    Button(action: openSkillsInBrowser) {
                                        HStack {
                                            Image(systemName: "globe")
                                            Text("在浏览器中查看全部")
                                            Image(systemName: "arrow.right")
                                        }
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(TechColors.accentCyan)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6)
                                                .stroke(TechColors.accentCyan.opacity(0.5), lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .padding(.top, 8)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .frame(width: 380, height: 560)
    }

    // MARK: - Header
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("OpenClaw")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(TechColors.textPrimary)

                Text("配置看板")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(TechColors.textTertiary)
            }

            Spacer()

            Button(action: {
                configReader.refresh()
            }) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(TechColors.accentCyan)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .stroke(TechColors.accentCyan.opacity(0.3), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(TechColors.backgroundCard.opacity(0.5))
    }

    // MARK: - 打开技能页面
    private func openSkillsInBrowser() {
        // 先生成 HTML
        generateSkillsHTML()

        // 等待一下确保文件生成
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let skillsPath = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent(".openclaw/workspace/skills/skills.html")

            if FileManager.default.fileExists(atPath: skillsPath.path) {
                NSWorkspace.shared.open(skillsPath)
            } else {
                // 如果还没生成，同步再生成一次
                self.generateSkillsHTMLSync()
                if FileManager.default.fileExists(atPath: skillsPath.path) {
                    NSWorkspace.shared.open(skillsPath)
                }
            }
        }
    }

    private func generateSkillsHTML() {
        let scriptPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Desktop/vibecoding/clawboard/OpenClawMenuBar/generate_skills_html.py")

        if FileManager.default.fileExists(atPath: scriptPath.path) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
            process.arguments = [scriptPath.path]
            try? process.run()
        }
    }

    private func generateSkillsHTMLSync() {
        let scriptPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Desktop/vibecoding/clawboard/OpenClawMenuBar/generate_skills_html.py")

        if FileManager.default.fileExists(atPath: scriptPath.path) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
            process.arguments = [scriptPath.path]
            try? process.run()
            process.waitUntilExit()
        }
    }
}

// MARK: - 科技风卡片组件
struct TechCard<Content: View>: View {
    let icon: String
    let title: String
    let accentColor: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题栏
            HStack(spacing: 8) {
                Text(icon)
                    .font(.system(size: 14))

                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(TechColors.textPrimary)

                Spacer()

                // 装饰线条
                HStack(spacing: 4) {
                    ForEach(0..<3) { _ in
                        Circle()
                            .fill(accentColor.opacity(0.6))
                            .frame(width: 4, height: 4)
                    }
                }
            }

            // 内容
            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(TechColors.backgroundCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    LinearGradient(
                        colors: [accentColor.opacity(0.0), accentColor.opacity(0.4), accentColor.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: accentColor.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// MARK: - 信息行组件
struct InfoRow: View {
    let label: String
    let value: String
    var isMultiLine: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label + ":")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(TechColors.textTertiary)
                .frame(width: 72, alignment: .leading)

            Text(value)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(TechColors.textPrimary)
                .lineLimit(isMultiLine ? 2 : 1)
        }
    }
}

// MARK: - 状态徽章
struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(color.opacity(0.15))
            )
            .overlay(
                Capsule()
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
    }
}

// MARK: - 渠道状态行
struct ChannelRow: View {
    let name: String
    let status: String

    var statusColor: Color {
        switch status {
        case "enabled":
            return TechColors.accentGreen
        case "configuring":
            return TechColors.accentOrange
        default:
            return TechColors.textTertiary
        }
    }

    var statusText: String {
        switch status {
        case "enabled":
            return "● 已启用"
        case "configuring":
            return "◐ 配置中"
        default:
            return "○ 未配置"
        }
    }

    var body: some View {
        HStack {
            Text(name)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(TechColors.textSecondary)

            Spacer()

            Text(statusText)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(statusColor)
        }
    }
}

// MARK: - 定时任务行
struct CronJobRow: View {
    let job: CronJob

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // 状态指示
            Circle()
                .fill(job.enabled ? TechColors.accentGreen : TechColors.textTertiary)
                .frame(width: 6, height: 6)
                .padding(.top, 5)

            VStack(alignment: .leading, spacing: 4) {
                Text(job.name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(TechColors.textPrimary)

                if let payload = job.payloadText {
                    Text(payload)
                        .font(.system(size: 10))
                        .foregroundColor(TechColors.textTertiary)
                        .lineLimit(1)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - 技能行
struct SkillRow: View {
    let skill: SkillInfo

    var body: some View {
        HStack(spacing: 8) {
            // 图标
            Image(systemName: "sparkles")
                .font(.system(size: 10))
                .foregroundColor(TechColors.accentPurple)

            VStack(alignment: .leading, spacing: 2) {
                Text(skill.name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(TechColors.textPrimary)

                if !skill.description.isEmpty {
                    Text(skill.description)
                        .font(.system(size: 10))
                        .foregroundColor(TechColors.textTertiary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(skill.version)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(TechColors.accentCyan.opacity(0.7))
        }
        .padding(.vertical, 4)
    }
}
