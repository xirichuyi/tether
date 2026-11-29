#if canImport(SwiftUI)
import SwiftUI
import RemoteCCCore

struct MachineHomeView: View {
    @EnvironmentObject private var model: AppModel
    private var recent: [ChatSession] { Array(model.machineSessions.filter { $0.archived != true && !model.projectMissing($0) }.prefix(6)) }
    private var syncing: Bool { model.currentConfig.map { model.syncingMachines.contains($0.key) } ?? false }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    Spacer(minLength: 42)
                    content
                    Spacer(minLength: 96)
                }
                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
    }

    @ViewBuilder private var content: some View {
        if model.currentConfig == nil {
            GettingStartedView()
                .frame(maxWidth: 620, alignment: .leading)
                .padding(.horizontal, 40)
                .frame(maxWidth: .infinity)
        } else if let config = model.currentConfig {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 52) {
                    homeHero(config).frame(width: 318, alignment: .leading)
                    recentColumn.frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: 820, alignment: .leading)
                VStack(alignment: .leading, spacing: 34) {
                    homeHero(config)
                    recentColumn
                }
                .frame(maxWidth: 620, alignment: .leading)
            }
            .padding(.horizontal, 40)
            .frame(maxWidth: .infinity)
        }
    }

    private func homeHero(_ config: ConnectionConfig) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 10) {
                Text("开始工作")
                    .font(WorkbenchMetrics.display)
                    .foregroundStyle(WorkbenchTheme.ink)
                Rectangle().fill(WorkbenchTheme.accent).frame(width: 46, height: 2)
                Text(config.displayName)
                    .font(.callout)
                    .foregroundStyle(WorkbenchTheme.inkMuted)
                    .lineSpacing(4)
            }
            if !model.isConnected {
                if model.connectionState.status == .error, !model.connectionState.error.isEmpty {
                    ConnectionFailureNotice(config: config, error: model.connectionState.error)
                } else {
                    HStack(spacing: 12) {
                        Button(syncing ? "正在连接…" : "连接机器") { model.perform { try await model.connect(config) } }
                            .buttonStyle(WorkbenchButtonStyle(prominent: true))
                            .disabled(syncing)
                        if syncing { ProgressView().controlSize(.small) }
                    }
                }
            }
            MachineHealthBanner()
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { startActions }
                VStack(spacing: 8) { startActions }
            }
            .disabled(!model.isConnected)
            .opacity(model.isConnected ? 1 : 0.45)
        }
    }

    @ViewBuilder private var startActions: some View {
        startAction(
            title: "在主目录开始", detail: "直接使用这台机器的主目录", icon: "house",
            prominent: model.isConnected && recent.isEmpty
        ) {
            model.perform { try await model.chooseProject("~") }
        }
        startAction(title: "打开项目", detail: "浏览或新建远端文件夹", icon: "folder.badge.plus") {
            model.openProjectPicker()
        }
    }

    private var recentColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("最近对话")
                    .font(WorkbenchMetrics.sectionTitle)
                    .foregroundStyle(WorkbenchTheme.ink)
                Spacer()
                if syncing {
                    ProgressView().controlSize(.small)
                } else {
                    Button {
                        if let config = model.currentConfig { Task { await model.discoverHistory(config) } }
                    } label: {
                        WorkbenchIcon(symbol: "arrow.clockwise")
                    }
                    .buttonStyle(WorkbenchIconButtonStyle(size: 24))
                    .disabled(!model.isConnected)
                    .help("同步远端历史")
                    .accessibilityLabel("同步远端历史")
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 8)
            .overlay(alignment: .bottom) {
                Rectangle().fill(WorkbenchTheme.separator).frame(height: 1)
            }

            if recent.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(syncing ? "正在读取远端历史…" : "还没有对话")
                        .font(WorkbenchMetrics.ui)
                    Text(model.historyStatus)
                        .font(.callout)
                        .foregroundStyle(WorkbenchTheme.inkMuted)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(WorkbenchTheme.separator).frame(height: 1)
                }
            } else {
                VStack(spacing: 0) {
                    ForEach(recent) { session in
                        recentRow(session)
                    }
                }
            }
        }
    }

    private func recentRow(_ session: ChatSession) -> some View {
        Button { model.select(session.id) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(historyDisplayTitle(session.name))
                        .font(WorkbenchMetrics.ui)
                        .foregroundStyle(WorkbenchTheme.ink)
                        .lineLimit(1)
                    Text(session.directory)
                        .font(WorkbenchMetrics.caption)
                        .foregroundStyle(WorkbenchTheme.inkMuted)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength: 14)
                Text(Date(timeIntervalSince1970: session.updatedAt / 1000), format: .dateTime.month().day())
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(WorkbenchTheme.inkDim)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(WorkbenchTheme.inkDim)
            }
        }
        .buttonStyle(WorkbenchIndexRowStyle())
    }

    private func startAction(
        title: String, detail: String, icon: String, prominent: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                WorkbenchIcon(symbol: icon)
                    .foregroundStyle(prominent ? WorkbenchTheme.accent : WorkbenchTheme.inkMuted)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(WorkbenchMetrics.ui.weight(.medium))
                        .foregroundStyle(WorkbenchTheme.ink)
                    Text(detail)
                        .font(WorkbenchMetrics.caption)
                        .foregroundStyle(WorkbenchTheme.inkMuted)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(WorkbenchTheme.inkDim)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
        }
        .buttonStyle(WorkbenchCardButtonStyle(prominent: prominent))
    }
}

/// First launch: a heading and the way to add a server.
struct GettingStartedView: View {
    @EnvironmentObject private var model: AppModel
    static let helpURL = URL(string: "https://github.com/xirichuyi/tether/blob/HEAD/docs/getting-started.md")!

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            BrandIcon(size: 50)
            VStack(alignment: .leading, spacing: 10) {
                Text("欢迎使用 Tether")
                    .font(WorkbenchMetrics.display)
                    .foregroundStyle(WorkbenchTheme.ink)
                Rectangle().fill(WorkbenchTheme.accent).frame(width: 46, height: 2)
                Text("把 macOS 变成远端 Claude 项目的清晰工作台。")
                    .font(.callout)
                    .foregroundStyle(WorkbenchTheme.inkMuted)
            }
            HStack(spacing: 12) {
                Button { model.showConnect = true } label: { Label("添加服务器", systemImage: "plus") }
                    .buttonStyle(WorkbenchButtonStyle(prominent: true))
                Link("入门指南", destination: Self.helpURL).font(.callout)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
#endif
