import Foundation

struct OpenClawConfig {
    var user: UserInfo?
    var identity: IdentityInfo?
    var memory: MemoryInfo?
    var cronJobs: CronJobsInfo?
    var gateway: GatewayInfo?
    var channels: ChannelsInfo?
    var models: ModelsInfo?
    var skills: [SkillInfo] = []
}

struct UserInfo {
    var name: String
    var callName: String
    var timezone: String
    var notes: String
}

struct IdentityInfo {
    var name: String
    var creature: String
    var vibe: String
    var emoji: String
}

struct MemoryInfo {
    var longTermFile: String
    var todayFile: String
    var totalFiles: Int
}

struct CronJob: Identifiable {
    var id: String
    var name: String
    var enabled: Bool
    var schedule: String
    var nextRunAtMs: Int64?
    var payloadText: String?
}

struct CronJobsInfo {
    var totalJobs: Int
    var jobs: [CronJob] = []
}

struct GatewayInfo {
    var port: Int
    var mode: String
    var tokenPreview: String
    var deniedCommands: Int
}

struct ChannelsInfo {
    var imessage: ChannelStatus?
    var telegram: ChannelStatus?
}

struct ChannelStatus {
    var enabled: Bool
    var status: String  // "enabled", "disabled", "configuring"
}

struct ModelsInfo {
    var defaultModel: String
    var availableModels: [String]
}

struct SkillInfo: Identifiable {
    var id: String { name }
    var name: String
    var path: String
    var description: String
    var version: String
}
