import Process

extension Clever.Cloud {
    public struct Failure: Swift.Error, Sendable, Equatable, CustomStringConvertible {
        public let description: Swift.String

        public init(_ description: Swift.String) {
            self.description = description
        }
    }
}

extension Clever.Cloud.Failure {
    init(_ output: Process.Output) {
        self.init(output.said.isEmpty ? output.exit : "\(output.said)\n\(output.exit)")
    }
}

extension Clever.Cloud.Failure: Swift.Hashable {}
