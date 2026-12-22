public import Tagged

extension Clever.Cloud {
    public struct Application: Sendable, Equatable {
        public let id: ID

        public let name: Alias

        public init(id: ID, name: Alias) {
            self.id = id
            self.name = name
        }
    }
}

extension Clever.Cloud.Application {
    public typealias ID = Tagged<Clever.Cloud.Application, Swift.String>

    public typealias Alias = Tagged<Clever.Cloud.Application.ID, Swift.String>
}

extension Clever.Cloud.Application: Swift.Hashable {}
