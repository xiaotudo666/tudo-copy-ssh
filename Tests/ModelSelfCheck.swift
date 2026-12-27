import Foundation

@main struct ModelSelfCheck {
    static func main() throws {
        let turn = ConversationTurn(command: "pwd")
        precondition(turn.command == "pwd")
        let encoded = try JSONEncoder().encode(turn)
        let decoded = try JSONDecoder().decode(ConversationTurn.self, from: encoded)
        precondition(decoded == turn)
        print("Model self-check passed")
    }
}
