import Foundation

class ConfigReader: ObservableObject {
    @Published var config = OpenClawConfig()

    private let openclawPath = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".openclaw")

    func refresh() {
        Task {
            await loadConfig()
        }
    }

    @MainActor
    func loadConfig() async {
        var newConfig = OpenClawConfig()

        // 读取 USER.md
        newConfig.user = readUserInfo()

        // 读取 IDENTITY.md
        newConfig.identity = readIdentityInfo()

        // 读取记忆信息
        newConfig.memory = readMemoryInfo()

        // 读取 cron jobs
        newConfig.cronJobs = readCronJobs()

        // 读取 openclaw.json
        if let gatewayInfo = readGatewayInfo() {
            newConfig.gateway = gatewayInfo
        }

        if let channelsInfo = readChannelsInfo() {
            newConfig.channels = channelsInfo
        }

        if let modelsInfo = readModelsInfo() {
            newConfig.models = modelsInfo
        }

        // 读取技能
        newConfig.skills = readSkills()

        self.config = newConfig
    }

    private func readUserInfo() -> UserInfo? {
        let path = openclawPath.appendingPathComponent("workspace/USER.md")
        guard let content = try? String(contentsOf: path, encoding: .utf8) else { return nil }

        var name = ""
        var callName = ""
        var timezone = ""
        var notes = ""

        let lines = content.components(separatedBy: .newlines)
        for line in lines {
            if line.hasPrefix("- **Name:**") {
                name = line.replacingOccurrences(of: "- **Name:**", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("- **What to call them:**") {
                callName = line.replacingOccurrences(of: "- **What to call them:**", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("- **Timezone:**") {
                timezone = line.replacingOccurrences(of: "- **Timezone:**", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("- **Notes:**") {
                notes = line.replacingOccurrences(of: "- **Notes:**", with: "").trimmingCharacters(in: .whitespaces)
            }
        }

        return UserInfo(name: name, callName: callName, timezone: timezone, notes: notes)
    }

    private func readIdentityInfo() -> IdentityInfo? {
        let path = openclawPath.appendingPathComponent("workspace/IDENTITY.md")
        guard let content = try? String(contentsOf: path, encoding: .utf8) else { return nil }

        var name = ""
        var creature = ""
        var vibe = ""
        var emoji = ""

        let lines = content.components(separatedBy: .newlines)
        for line in lines {
            if line.hasPrefix("- **Name:**") {
                name = line.replacingOccurrences(of: "- **Name:**", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("- **Creature:**") {
                creature = line.replacingOccurrences(of: "- **Creature:**", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("- **Vibe:**") {
                vibe = line.replacingOccurrences(of: "- **Vibe:**", with: "").trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("- **Emoji:**") {
                emoji = line.replacingOccurrences(of: "- **Emoji:**", with: "").trimmingCharacters(in: .whitespaces)
            }
        }

        return IdentityInfo(name: name, creature: creature, vibe: vibe, emoji: emoji)
    }

    private func readMemoryInfo() -> MemoryInfo? {
        let memoryPath = openclawPath.appendingPathComponent("workspace/memory")

        guard FileManager.default.fileExists(atPath: memoryPath.path) else {
            return MemoryInfo(longTermFile: "MEMORY.md", todayFile: "", totalFiles: 0)
        }

        let fileManager = FileManager.default
        guard let files = try? fileManager.contentsOfDirectory(atPath: memoryPath.path) else {
            return MemoryInfo(longTermFile: "MEMORY.md", todayFile: "", totalFiles: 0)
        }

        let mdFiles = files.filter { $0.hasSuffix(".md") }

        // 动态获取今天日期
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: Date())

        let todayFile = mdFiles.first { $0.contains(today) } ?? ""

        return MemoryInfo(longTermFile: "MEMORY.md", todayFile: todayFile, totalFiles: mdFiles.count)
    }

    private func readCronJobs() -> CronJobsInfo? {
        let path = openclawPath.appendingPathComponent("cron/jobs.json")
        guard let data = try? Data(contentsOf: path),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let jobs = json["jobs"] as? [[String: Any]] else {
            return CronJobsInfo(totalJobs: 0, jobs: [])
        }

        var cronJobs: [CronJob] = []
        for job in jobs {
            let id = job["id"] as? String ?? ""
            let name = job["name"] as? String ?? ""
            let enabled = job["enabled"] as? Bool ?? false

            var schedule = ""
            if let scheduleObj = job["schedule"] as? [String: Any] {
                schedule = scheduleObj["expr"] as? String ?? ""
            }

            var nextRunAtMs: Int64? = nil
            if let state = job["state"] as? [String: Any] {
                nextRunAtMs = state["nextRunAtMs"] as? Int64
            }

            var payloadText: String? = nil
            if let payload = job["payload"] as? [String: Any] {
                payloadText = payload["text"] as? String
            }

            cronJobs.append(CronJob(
                id: id,
                name: name,
                enabled: enabled,
                schedule: schedule,
                nextRunAtMs: nextRunAtMs,
                payloadText: payloadText
            ))
        }

        return CronJobsInfo(totalJobs: jobs.count, jobs: cronJobs)
    }

    private func readGatewayInfo() -> GatewayInfo? {
        let path = openclawPath.appendingPathComponent("openclaw.json")
        guard let data = try? Data(contentsOf: path),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let gateway = json["gateway"] as? [String: Any] else {
            return nil
        }

        let port = gateway["port"] as? Int ?? 0
        let mode = gateway["mode"] as? String ?? ""

        // 提取 token 预览
        var tokenPreview = "..."
        if let auth = gateway["auth"] as? [String: Any],
           let token = auth["token"] as? String {
            tokenPreview = String(token.prefix(6)) + "..."
        }

        // 提取禁止命令数量
        var deniedCount = 0
        if let nodes = gateway["nodes"] as? [String: Any],
           let denyCommands = nodes["denyCommands"] as? [String] {
            deniedCount = denyCommands.count
        }

        return GatewayInfo(port: port, mode: mode, tokenPreview: tokenPreview, deniedCommands: deniedCount)
    }

    private func readChannelsInfo() -> ChannelsInfo? {
        let path = openclawPath.appendingPathComponent("openclaw.json")
        guard let data = try? Data(contentsOf: path),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let channels = json["channels"] as? [String: Any] else {
            return nil
        }

        var result = ChannelsInfo()

        if let imessage = channels["imessage"] as? [String: Any] {
            let enabled = imessage["enabled"] as? Bool ?? false
            result.imessage = ChannelStatus(
                enabled: enabled,
                status: enabled ? "enabled" : "disabled"
            )
        }

        // Telegram 状态从配置文件判断
        let telegramConfigPath = openclawPath.appendingPathComponent("telegram_proxy_config.json")
        if FileManager.default.fileExists(atPath: telegramConfigPath.path) {
            result.telegram = ChannelStatus(enabled: false, status: "configuring")
        } else {
            result.telegram = ChannelStatus(enabled: false, status: "not_configured")
        }

        return result
    }

    private func readModelsInfo() -> ModelsInfo? {
        let path = openclawPath.appendingPathComponent("openclaw.json")
        guard let data = try? Data(contentsOf: path),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let models = json["models"] as? [String: Any],
              let providers = models["providers"] as? [String: Any],
              let minimax = providers["minimax-portal"] as? [String: Any],
              let modelList = minimax["models"] as? [[String: Any]] else {
            return nil
        }

        let availableModels = modelList.compactMap { $0["name"] as? String }

        // 读取默认模型
        var defaultModel = "MiniMax-M2.5"
        if let agents = json["agents"] as? [String: Any],
           let defaults = agents["defaults"] as? [String: Any],
           let model = defaults["model"] as? [String: String],
           let primary = model["primary"] as? String {
            defaultModel = primary.replacingOccurrences(of: "minimax-portal/", with: "")
        }

        return ModelsInfo(defaultModel: defaultModel, availableModels: availableModels)
    }

    private func readSkills() -> [SkillInfo] {
        let skillsPath = openclawPath.appendingPathComponent("workspace/skills")
        guard FileManager.default.fileExists(atPath: skillsPath.path) else { return [] }

        let fileManager = FileManager.default
        guard let items = try? fileManager.contentsOfDirectory(atPath: skillsPath.path) else { return [] }

        var skills: [SkillInfo] = []

        for item in items where !item.hasPrefix(".") {
            let itemPath = skillsPath.appendingPathComponent(item)

            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: itemPath.path, isDirectory: &isDirectory),
                  isDirectory.boolValue else { continue }

            // 读取 SKILL.md 获取描述和版本
            let skillMdPath = itemPath.appendingPathComponent("SKILL.md")
            var description = ""
            var version = "v1.0.0"

            if let content = try? String(contentsOf: skillMdPath, encoding: .utf8) {
                let lines = content.components(separatedBy: .newlines)
                for line in lines {
                    if line.hasPrefix("# ") && description.isEmpty {
                        description = line.replacingOccurrences(of: "# ", with: "").trimmingCharacters(in: .whitespaces)
                    } else if line.hasPrefix("**Version:") || line.hasPrefix("- **Version:") {
                        version = line.replacingOccurrences(of: "**Version:", with: "").replacingOccurrences(of: "- **Version:", with: "").replacingOccurrences(of: "**", with: "").trimmingCharacters(in: .whitespaces)
                    }
                }
            }

            skills.append(SkillInfo(name: item, path: itemPath.path, description: description, version: version))
        }

        return skills.sorted { $0.name < $1.name }
    }
}
