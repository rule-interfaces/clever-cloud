#if Release
    public import Clever_Cloud
    public import Release_Server

    extension Clever.Cloud.Application {
        public func dockerfile(_ image: OCI.Distribution.Reference) -> Swift.String {
            "# What Clever Cloud runs: \(name.underlying), built and pushed by its release.\nFROM \(image)\n"
        }

        public static func image(in dockerfile: Swift.String) -> OCI.Distribution.Reference? {
            dockerfile.split(separator: "\n").first { $0.hasPrefix("FROM ") }.flatMap { OCI.Distribution.Reference(rawValue: Swift.String($0.dropFirst(5))) }
        }
    }
#endif
