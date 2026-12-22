extension Clever.Cloud.Deployment {
    public enum State: Sendable, Equatable {
        case working

        case running

        case failed(Swift.String)
    }
}

extension Clever.Cloud.Deployment.State: Swift.Hashable {}
