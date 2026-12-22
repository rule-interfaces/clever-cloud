#if Release
    import Clever_Cloud
    import Clever_Cloud_Release
    import Release_Server
    import Synchronization
    import Testing

    @Suite
    struct `Release.Server.Host.clever Tests` {
        static let head = Swift.String(repeating: "c1", count: 20)

        static let application = Clever.Cloud.Application(id: "app_1", name: "product")

        final class World: Sendable {
            // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
            let lines = Mutex<[Swift.String]>([])
            // SAFETY: a Mutex, not an actor: it guards only short writes and reads of these files, none across an await; no atomic holds a dictionary.
            let files = Mutex<[Swift.String: Swift.String]>([:])

            func host(failing: Swift.String? = nil) -> Release.Server.Host {
                let program = Process.Program(
                    running: .init { input throws(Process.Error) in
                        let line = input.configuration.arguments.dropFirst().joined(separator: " ")
                        self.lines.withLock { $0.append(line) }
                        let failed = failing.map { line.contains($0) } ?? false
                        let text =
                            if line.hasSuffix("rev-parse HEAD") {
                                `Release.Server.Host.clever Tests`.head
                            } else if line.hasPrefix("clever activity") {
                                #"[{"uuid":"deployment_1","state":"FAIL","commit":"\#(`Release.Server.Host.clever Tests`.head)"}]"#
                            } else {
                                ""
                            }
                        return Process.Output(status: .exited(code: failed ? 1 : 0), stdout: Swift.Array((failed ? "" : text).utf8), stderr: [])
                    },
                    path: ["/usr/bin"]
                )
                return .clever(
                    .process(program),
                    application: `Release.Server.Host.clever Tests`.application,
                    folder: "/r/deploy",
                    program: program,
                    write: { text, path throws(Release.Server.Cause) in self.files.withLock { $0[path.string] = text } },
                    read: { path in self.files.withLock { $0[path.string] } }
                )
            }
        }

        static func image() throws -> OCI.Distribution.Reference {
            try OCI.Distribution.Reference("ghcr.io/owner/product@sha256:" + Swift.String(repeating: "ab", count: 32))
        }

        @Test
        func `the deploy repository names the image by its digest`() throws {
            let image = try Self.image()
            let dockerfile = Self.application.dockerfile(image)
            #expect(Clever.Cloud.Application.image(in: dockerfile) == image)
        }

        @Test
        func `a deploy writes the image, links the folder once and hands the commit over`() throws {
            let world = World()
            let host = world.host()
            #expect(host.running() == nil)
            let image = try Self.image()
            let handover = try host.deploy(image)
            #expect(handover.commit.description == Self.head)
            #expect(host.running() == image)
            let lines = world.lines.withLock { $0 }
            #expect(lines.contains("clever link app_1 --alias product"))
            #expect(lines.contains("git -C /r/deploy add Dockerfile"))
            #expect(lines.last?.hasPrefix("clever deploy") == true)
        }

        @Test
        func `a refused link stops the deploy with what was said`() throws {
            let image = try Self.image()
            #expect(throws: Release.Server.Cause("exit status 1")) { try World().host(failing: "clever link").deploy(image) }
            #expect(throws: Release.Server.Cause("exit status 1")) { try World().host(failing: "add Dockerfile").deploy(image) }
        }

        @Test
        func `the host's deployments are the application's`() throws {
            let deployments = try World().host().deployments()
            #expect(deployments == [.init(id: "deployment_1", commit: try Git.Object.ID(Self.head), state: .failed("FAIL"))])
            #expect(throws: Release.Server.Cause("exit status 1")) { try World().host(failing: "activity").deployments() }
        }
    }
#endif
