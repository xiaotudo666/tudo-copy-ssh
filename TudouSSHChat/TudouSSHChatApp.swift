import SwiftUI

@main struct TudouSSHChatApp: App {
    @StateObject private var appState = AppState()
    var body: some Scene { WindowGroup("tudo-copy-ssh") { ContentView().environmentObject(appState).frame(minWidth: 900, minHeight: 600) }.windowStyle(.hiddenTitleBar).commands { CommandGroup(after: .textEditing) { Button("Copy Latest Turn") { appState.copyLatest() }.keyboardShortcut("c", modifiers: [.command, .shift]) } } }
}

extension AppState {
    func copyLatest() { guard let id = selectedServerID, let turn = turns[id]?.last else { showToast("Nothing to copy yet"); return }; copyBoth(turn); showToast("Copied latest command + output") }
}
