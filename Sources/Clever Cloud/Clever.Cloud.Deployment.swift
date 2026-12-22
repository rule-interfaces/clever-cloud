public import Git
import IETF_RFC_8259
public import Tagged

extension Clever.Cloud {
    public struct Deployment: Sendable, Equatable {
        public let id: ID
        public let commit: Git.Object.ID
        public let state: State

        public init(id: ID, commit: Git.Object.ID, state: State) {
            self.id = id
            self.commit = commit
            self.state = state
        }
    }
}

extension Clever.Cloud.Deployment {
    public typealias ID = Tagged<Clever.Cloud.Deployment, Swift.String>

    public static func listed(_ activity: Swift.String) -> [Clever.Cloud.Deployment]? {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(Swift.Array(activity.utf8).map(Byte.init(bitPattern:)))
        } catch {
            return nil
        }
        guard let entries = value.array else { return nil }
        return entries.compactMap { entry in
            guard
                let id = entry["uuid"]?.string,
                let commit = entry["commit"]?.string.flatMap(Git.Object.ID.init(rawValue:)),
                let state = entry["state"]?.string
            else { return nil }
            let parsed: State =
                switch state {
                case "OK": .running
                case "WIP": .working
                default: .failed(state)
                }
            return .init(id: .init(_unchecked: id), commit: commit, state: parsed)
        }
    }
}
