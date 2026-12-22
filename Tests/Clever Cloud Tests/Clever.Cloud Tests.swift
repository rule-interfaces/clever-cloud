import Clever_Cloud
import Synchronization
import Testing

@Suite
struct `Clever.Cloud Tests` {
    static let commits = ["c1", "c2", "c3"].map { Swift.String(repeating: $0, count: 20) }

    static let activity = """
        [{"uuid":"deployment_1","date":1,"state":"OK","action":"DEPLOY","commit":"\(commits[0])","cause":"Git"},
         {"uuid":"deployment_2","date":2,"state":"FAIL","action":"DEPLOY","commit":"\(commits[1])","cause":"Git"},
         {"uuid":"deployment_3","date":3,"state":"WIP","action":"DEPLOY","commit":"\(commits[2])","cause":"Git"}]
        """

    static let application = Clever.Cloud.Application(id: "app_1", name: "product")

    final class Calls: Sendable {
        // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
        let seen = Mutex<[Process.Spawn.Configuration]>([])

        func program(_ code: Swift.Int32 = 0, saying text: Swift.String = "") -> Process.Program {
            Process.Program(
                running: .init { input throws(Process.Error) in
                    self.seen.withLock { $0.append(input.configuration) }
                    return Process.Output(status: .exited(code: code), stdout: Swift.Array(text.utf8), stderr: [])
                },
                path: ["/usr/bin"]
            )
        }

        var lines: [[Swift.String]] { seen.withLock { $0.map { Swift.Array($0.arguments.dropFirst()) } } }

        var folders: [Path::Path?] { seen.withLock { $0.map(\.directory) } }
    }

    @Test
    func `the activity is read as deployments: OK runs, WIP deploys, any other state stopped it`() throws {
        let commits = try Self.commits.map { try Git.Object.ID($0) }
        #expect(
            Clever.Cloud.Deployment.listed(Self.activity) == [
                .init(id: "deployment_1", commit: commits[0], state: .running),
                .init(id: "deployment_2", commit: commits[1], state: .failed("FAIL")),
                .init(id: "deployment_3", commit: commits[2], state: .working),
            ]
        )
        #expect(Clever.Cloud.Deployment.listed("Error: not logged in") == nil)
    }

    @Test
    func `the activity is asked by the application's id, from no folder`() throws {
        let calls = Calls()
        let deployments = try Clever.Cloud.API.process(calls.program(saying: "[]")).activity(of: "app_1")
        #expect(deployments.isEmpty)
        #expect(calls.lines == [["clever", "activity", "--app", "app_1", "--format", "json"]])
        #expect(calls.folders == [nil])
    }

    @Test
    func `an activity that is refused or no list throws what was said`() {
        let refused = Clever.Cloud.API.process(Calls().program(1, saying: "not logged in"))
        #expect(throws: Clever.Cloud.Failure("not logged in\nexit status 1")) { try refused.activity(of: "app_1") }
        let prose = Clever.Cloud.API.process(Calls().program(saying: "hello"))
        #expect(throws: Clever.Cloud.Failure("clever activity answered no list of deployments:\nhello")) { try prose.activity(of: "app_1") }
    }

    @Test
    func `a folder is linked to the application under its name`() throws {
        let calls = Calls()
        try Clever.Cloud.API.process(calls.program()).link(Self.application, in: "/r/deploy")
        #expect(calls.lines == [["clever", "link", "app_1", "--alias", "product"]])
        #expect(calls.folders == ["/r/deploy"])
        #expect(throws: Clever.Cloud.Failure("exit status 1")) {
            try Clever.Cloud.API.process(calls.program(1)).link(Self.application, in: "/r/deploy")
        }
    }

    @Test
    func `a deploy says what was said, and its exit when it failed`() {
        let calls = Calls()
        #expect(Clever.Cloud.API.process(calls.program(saying: "started")).deploy(from: "/r/deploy") == "started")
        #expect(Clever.Cloud.API.process(calls.program(1, saying: "refused")).deploy(from: "/r/deploy") == "refused\nexit status 1")
        #expect(calls.lines.first == ["clever", "deploy", "--force", "--quiet", "--exit-on", "deploy-start", "--same-commit-policy", "rebuild"])
    }
}
