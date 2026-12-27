import SwiftUI

enum AppTab: Hashable { case ssh, sftp }

struct ContentView: View {
    @EnvironmentObject var app: AppState
    @State private var editing: Server?
    @State private var draft = ""
    @State private var showingSettings = false
    @State private var selectedTab: AppTab = .ssh

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                HStack(spacing: 6) {
                    tabButton("SSH", icon: "terminal", tab: .ssh)
                    tabButton("SFTP", icon: "folder", tab: .sftp)
                    Spacer()
                    Button { showingSettings = true } label: { Label("Settings", systemImage: "gearshape") }
                        .buttonStyle(.bordered)
                }
                HStack(spacing: 8) {
                    Image("tudo-copy-ssh").resizable().scaledToFit().frame(width: 28, height: 28)
                    Text("tudo-copy-ssh").font(.headline)
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(.bar)
            Divider()
            if selectedTab == .ssh {
                HStack(spacing: 0) {
                    sidebar
                    Divider()
                    main
                }
            } else {
                SFTPView(onEdit: { editing = $0 })
            }
        }
        .sheet(item: $editing) { server in
            ServerEditor(server: server) { value, password in
                if app.servers.contains(where: { $0.id == value.id }) { app.update(value) } else { app.add(value) }
                if value.authMethod == .password, !password.isEmpty { LocalCredentialStore.save(password, for: "password.\(value.id.uuidString)") }
                else if value.authMethod != .password { LocalCredentialStore.delete("password.\(value.id.uuidString)") }
                editing = nil
            }.environmentObject(app)
        }
        .sheet(isPresented: $showingSettings) { SettingsView().environmentObject(app) }
        .overlay(alignment: .bottom) {
            if !app.toast.isEmpty { Text(app.toast).padding(.horizontal, 14).padding(.vertical, 8).background(.regularMaterial, in: Capsule()).padding() }
        }
    }

    func tabButton(_ title: String, icon: String, tab: AppTab) -> some View {
        Button { selectedTab = tab } label: {
            Label(title, systemImage: icon)
                .frame(minWidth: 86)
        }
        .buttonStyle(.borderedProminent)
        .tint(selectedTab == tab ? .accentColor : .gray.opacity(0.28))
    }

    var sidebar: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button { editing = Server() } label: { Label(app.t("添加服务器", "Add Server"), systemImage: "plus.circle.fill") }
            ScrollView {
                LazyVStack(spacing: 4) {
                ForEach(app.servers) { server in
                    HStack(spacing: 7) {
                        Circle().fill(color(for: app.sessions[server.id]?.state ?? .disconnected)).frame(width: 9)
                        Text(server.name)
                        Spacer()
                        Menu {
                            Button(app.t("编辑", "Edit")) { editing = server }
                            Button(app.t("复制一份", "Duplicate")) { var copy = server; copy.id = UUID(); copy.name += app.t(" 副本", " Copy"); app.add(copy) }
                            Divider()
                            Button(app.t("删除", "Delete"), role: .destructive) { app.remove(server) }
                        } label: { Image(systemName: "ellipsis") }
                        .menuStyle(.borderlessButton)
                    }
                    .padding(.horizontal, 6).padding(.vertical, 7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(app.selectedServerID == server.id ? Color.accentColor.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 7))
                    .contentShape(Rectangle())
                    .onTapGesture { app.selectedServerID = server.id }
                    .tag(server.id)
                }
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .frame(width: 200)
    }

    func color(for state: ConnectionState) -> Color {
        switch state { case .connected: .green; case .connecting: .yellow; case .error: .red; case .disconnected: .gray }
    }

    var main: some View {
            VStack(spacing: 0) {
            if let server = app.selectedServer {
                header(server)
                ScrollViewReader { scroll in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 14) {
                            ForEach(app.turns[server.id] ?? []) { turn in TurnView(serverID: server.id, turn: turn) }
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .onChange(of: app.turns[server.id]?.count) { _, _ in
                        if let last = app.turns[server.id]?.last { withAnimation { scroll.scrollTo(last.id, anchor: .bottom) } }
                    }
                }
                input(server)
            } else {
                ContentUnavailableView(app.t("暂无服务器", "No Server"), systemImage: "server.rack", description: Text(app.t("添加一个服务器即可开始。", "Add a server to get started.")))
            }
        }
    }

    func header(_ server: Server) -> some View {
        HStack {
            VStack(alignment: .leading) { Text(server.name).font(.title2.bold()); Text(statusText(server)).foregroundStyle(.secondary).font(.callout) }
            Spacer()
            Button(app.t("复制对话", "Copy Conversation")) { app.copyConversation(); app.showToast(app.t("对话已复制", "Conversation copied")) }
            switch app.sessions[server.id]?.state ?? .disconnected {
            case .connecting:
                Button(app.t("中断连接", "Interrupt Connection")) { app.sessions[server.id]?.disconnect() }
            case .connected:
                Button(app.t("断开", "Disconnect")) { app.sessions[server.id]?.disconnect() }
            default:
                Button(app.t("连接", "Connect")) { connect(server) }.buttonStyle(.borderedProminent)
            }
        }.padding(20).background(.bar)
    }

    func statusText(_ server: Server) -> String {
        switch app.sessions[server.id]?.state ?? .disconnected {
        case .connected: "🟢 " + app.t("已连接", "Connected")
        case .connecting: "🟡 " + app.t("连接中…", "Connecting…")
        case .error: "🔴 \(app.sessions[server.id]?.errorMessage ?? app.t("连接错误", "Connection error"))"
        case .disconnected: "⚪ " + app.t("未连接", "Disconnected")
        }
    }

    func connect(_ server: Server) { let session = app.sessions[server.id] ?? SSHSession(); app.attach(session, to: server.id); session.connect(to: server, password: LocalCredentialStore.load("password.\(server.id.uuidString)")) }

    func input(_ server: Server) -> some View {
        HStack(alignment: .bottom) {
            Text(app.sessions[server.id]?.shellPrompt ?? "")
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.head)
            TextField(app.t("输入 SSH 命令…", "Enter SSH command…"), text: $draft, axis: .vertical).textFieldStyle(.roundedBorder).onSubmit { execute(server) }
            Button { execute(server) } label: { Image(systemName: "arrow.up.circle.fill").font(.title) }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || app.sessions[server.id]?.state != .connected)
        }.padding(16).background(.bar)
    }

    func execute(_ server: Server) {
        let command = draft.trimmingCharacters(in: .whitespacesAndNewlines); guard !command.isEmpty else { return }
        draft = ""; let id = server.id; let turn = ConversationTurn(command: command); app.turns[id, default: []].append(turn)
        Task {
            let session = app.sessions[id] ?? SSHSession()
            let output = await session.run(command) { liveOutput in
                if let index = app.turns[id]?.lastIndex(where: { $0.id == turn.id }) { app.turns[id]![index].output = liveOutput }
            }
            if let index = app.turns[id]?.lastIndex(where: { $0.id == turn.id }) { app.turns[id]![index].output = output; app.turns[id]![index].status = .success; app.save() }
        }
    }
}

struct SFTPView: View {
    @EnvironmentObject var app: AppState
    let onEdit: (Server) -> Void
    @State private var localURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first ?? FileManager.default.homeDirectoryForCurrentUser
    @State private var localItems: [URL] = []
    @State private var remoteItems: [String] = []
    @State private var remotePath = ""
    @State private var loadingRemote = false

    var body: some View {
        HStack(spacing: 0) {
            filePane(title: "Local Computer", icon: "laptopcomputer", path: "Desktop", items: localItems) { url in
                if (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true { localURL = url; loadLocal() }
            }
            Divider()
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Remote Server", systemImage: "server.rack").font(.title2.bold())
                        Text(app.selectedServer?.name ?? "Select a server")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button { onEdit(Server()) } label: { Label("Add Server", systemImage: "plus") }
                }.padding(.horizontal, 20).padding(.top, 18)

                if let server = app.selectedServer, app.sessions[server.id]?.state == .connected {
                    // Once connected, keep the active server above the divider and
                    // reserve the area below for its remote files.
                    HStack(spacing: 7) {
                        Circle().fill(.green).frame(width: 8, height: 8)
                        Text(server.name).lineLimit(1)
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue)
                        Text("Connected").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(Color.accentColor.opacity(0.18), in: Capsule())
                    .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 16)
                    Divider()
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Label(remotePath.isEmpty ? "Remote Files" : remotePath, systemImage: "folder.fill")
                                Spacer()
                                if loadingRemote { ProgressView().controlSize(.small) }
                                Button { if let session = app.sessions[server.id] { loadRemote(session) } } label: { Image(systemName: "arrow.clockwise") }
                                    .buttonStyle(.borderless)
                            }
                            .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 8)
                            ForEach(remoteItems, id: \.self) { item in
                                Label(item, systemImage: item.hasSuffix("/") ? "folder" : "doc")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 20).padding(.vertical, 6)
                            }
                        }
                    }
                } else {
                    // Before connection, keep the complete server list below the
                    // divider so every server remains easy to select.
                    Divider()
                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(app.servers) { server in
                                HStack {
                                    Circle().fill(color(for: app.sessions[server.id]?.state ?? .disconnected)).frame(width: 9)
                                    Text(server.name)
                                    Spacer()
                                    Text(connectionText(server)).font(.caption).foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 20).padding(.vertical, 9)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(app.selectedServerID == server.id ? Color.accentColor.opacity(0.16) : .clear, in: RoundedRectangle(cornerRadius: 7))
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    app.selectedServerID = server.id
                                    if let session = app.sessions[server.id], session.state == .connected { loadRemote(session) }
                                }
                                .onTapGesture(count: 2) { app.selectedServerID = server.id; connect(server) }
                            }
                            if app.servers.isEmpty {
                                ContentUnavailableView("No Servers", systemImage: "server.rack", description: Text("Add a server to get started."))
                                    .frame(maxWidth: .infinity, minHeight: 220)
                            }
                        }.padding(12)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .onAppear { loadLocal() }
    }

    func filePane(title: String, icon: String, path: String, items: [URL], open: @escaping (URL) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Label(title, systemImage: icon).font(.title2.bold()).padding(20)
            Text(path).font(.caption).foregroundStyle(.secondary).lineLimit(1).truncationMode(.head).padding(.horizontal, 20)
            Divider().padding(.top, 12)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    ForEach(items, id: \.path) { url in
                        Button { open(url) } label: {
                            Label(url.lastPathComponent, systemImage: iconName(for: url))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 20).padding(.vertical, 6)
                        }.buttonStyle(.plain)
                    }
                }.padding(.vertical, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    func loadLocal() { localItems = (try? FileManager.default.contentsOfDirectory(at: localURL, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]))?.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending } ?? [] }
    func iconName(for url: URL) -> String { (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true ? "folder.fill" : "doc.fill" }
    func connectionText(_ server: Server) -> String { app.sessions[server.id]?.state == .connected ? "Connected" : "Not connected" }
    func color(for state: ConnectionState) -> Color { switch state { case .connected: .green; case .connecting: .yellow; case .error: .red; case .disconnected: .gray } }
    func connect(_ server: Server) {
        let session = app.sessions[server.id] ?? SSHSession()
        app.attach(session, to: server.id)
        remoteItems = []; remotePath = ""; session.connect(to: server, password: LocalCredentialStore.load("password.\(server.id.uuidString)"))
        Task { @MainActor in
            for _ in 0..<60 {
                if session.state == .connected { loadRemote(session); return }
                if session.state == .error || session.state == .disconnected { return }
                try? await Task.sleep(for: .milliseconds(250))
            }
        }
    }
    func loadRemote(_ session: SSHSession) {
        guard session.state == .connected else { return }
        loadingRemote = true
        Task { @MainActor in
            let output = await session.run("pwd; ls -la")
            let lines = output.split(whereSeparator: \.isNewline).map(String.init)
            remotePath = lines.first ?? "Remote Files"
            remoteItems = lines.dropFirst().filter { !$0.hasPrefix("total ") && !$0.isEmpty }
            loadingRemote = false
        }
    }
}

struct TurnView: View {
    @EnvironmentObject var app: AppState
    let serverID: UUID
    let turn: ConversationTurn
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack { Spacer(); bubble(title: app.t("你", "You"), icon: "person.fill", text: turn.command, color: .blue) }
            HStack {
                bubble(title: app.t("服务器", "Server"), icon: "server.rack", text: turn.output.isEmpty ? (turn.status == .running ? app.t("等待服务器输出…", "Waiting for server output…") : app.t("（无输出）", "(no output)")) : turn.output, color: .gray)
                Spacer(minLength: 48)
            }
            HStack {
                Spacer()
                Button(app.t("复制两份", "Copy Both")) { app.copyBoth(turn); app.showToast(app.t("命令和输出已复制", "Command + output copied")) }
                Text(statusText(turn.status)).font(.caption).foregroundStyle(.secondary)
            }
        }.id(turn.id)
    }

    func bubble(title: String, icon: String, text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon).font(.headline)
            Text(text).font(.system(.body, design: .monospaced)).textSelection(.enabled)
        }.padding(14).foregroundStyle(title == app.t("你", "You") ? .white : .primary).background(color.opacity(title == app.t("你", "You") ? 0.9 : 0.16), in: RoundedRectangle(cornerRadius: 16))
    }

    func statusText(_ status: TurnStatus) -> String {
        switch status {
        case .running: app.t("运行中", "Running")
        case .success: app.t("成功", "Success")
        case .failed: app.t("失败", "Failed")
        case .cancelled: app.t("已取消", "Cancelled")
        }
    }
}

struct ServerEditor: View {
    @EnvironmentObject var app: AppState
    @State var server: Server
    let onSave: (Server, String) -> Void
    @State private var password = ""
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(server.name == "New Server" ? app.t("添加服务器", "Add Server") : app.t("编辑服务器", "Edit Server")).font(.title2.bold())
            TextField(app.t("名称", "Name"), text: $server.name); TextField(app.t("主机 / IP", "Host / IP"), text: $server.host)
            HStack { TextField(app.t("端口", "Port"), value: $server.port, format: .number); TextField(app.t("用户名", "Username"), text: $server.username) }
            Picker(app.t("认证方式", "Authentication"), selection: $server.authMethod) { ForEach(AuthMethod.allCases, id: \.self) { Text($0 == .password ? app.t("密码", "Password") : app.t("SSH 私钥", "SSH Private Key")).tag($0) } }
            if server.authMethod == .password { SecureField(app.t("SSH 密码（保存在本地）", "SSH password (stored locally)"), text: $password) }
            if server.authMethod == .privateKey { HStack { TextField(app.t("SSH 私钥路径", "SSH private key path"), text: $server.privateKeyPath); Button(app.t("选择…", "Choose…")) { chooseKey() } } }
            HStack { Spacer(); Button(app.t("取消", "Cancel")) { dismiss() }; Button(app.t("保存", "Save")) { onSave(server, password) }.buttonStyle(.borderedProminent) }
        }.padding(24).frame(width: 480).onAppear { password = LocalCredentialStore.load("password.\(server.id.uuidString)") ?? "" }
    }
    func chooseKey() { let panel = NSOpenPanel(); panel.allowsMultipleSelection = false; panel.canChooseDirectories = false; if panel.runModal() == .OK { server.privateKeyPath = panel.url?.path ?? "" } }
}

struct SettingsView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        Form {
            Picker(app.t("界面语言", "Language"), selection: Binding(get: { app.language }, set: { app.setLanguage($0) })) {
                ForEach(AppLanguage.allCases) { Text($0.label).tag($0) }
            }
        }
        .padding(24).frame(width: 360)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button(app.t("完成", "Done")) { dismiss() } } }
    }
}
