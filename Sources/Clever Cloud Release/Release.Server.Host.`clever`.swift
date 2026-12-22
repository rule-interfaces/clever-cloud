#if Release
    public import Clever_Cloud
    public import Release_Server

    extension Release.Server.Host {
        public static func clever(
            _ cloud: Clever.Cloud.API,
            application: Clever.Cloud.Application,
            folder: Path::Path,
            program: Process.Program,
            write: @escaping @Sendable (_ text: Swift.String, _ path: Path::Path) throws(Release.Server.Cause) -> Void,
            read: @escaping @Sendable (_ path: Path::Path) -> Swift.String?
        ) -> Self {
            let dockerfile: Path::Path = folder / ("Dockerfile" as Path::Path)
            let link: Path::Path = folder / (".clever.json" as Path::Path)
            return Self(
                running: { _ in
                    read(dockerfile).flatMap(Clever.Cloud.Application.image(in:))
                },
                deploy: { input throws(Release.Server.Cause) in
                    try write(application.dockerfile(input.image), dockerfile)
                    let git = ["git", "-C", folder.string]
                    let run = { (arguments: [Swift.String]) throws(Release.Server.Cause) -> Process.Output in
                        let ran = program.run(arguments)
                        guard ran.succeeded else { throw Release.Server.Cause(ran.said.isEmpty ? ran.exit : "\(ran.said)\n\(ran.exit)") }
                        return ran
                    }
                    if !program.run(git + ["rev-parse", "--git-dir"]).succeeded {
                        _ = try run(["git", "init", "--quiet", "--initial-branch", "main", folder.string])
                    }
                    if read(link) == nil {
                        do throws(Clever.Cloud.Failure) {
                            try cloud.link(application, in: folder)
                        } catch {
                            throw Release.Server.Cause(error.description)
                        }
                    }
                    _ = program.run(git + ["config", "http.postBuffer", "157286400"])
                    _ = try run(git + ["add", "Dockerfile"])
                    if !program.run(git + ["diff", "--cached", "--quiet"]).succeeded {
                        _ = try run(git + ["commit", "--quiet", "--message", "Deploy \(input.image)"])
                    }
                    let head = Swift.String(program.run(git + ["rev-parse", "HEAD"]).output.trimming(where: \.isWhitespace))
                    guard let commit = Git.Object.ID(rawValue: head) else { throw .init("the deploy repository \(folder) has no commit") }
                    return .init(commit: commit, said: cloud.deploy(from: folder))
                },
                deployments: { _ throws(Release.Server.Cause) in
                    let listed: [Clever.Cloud.Deployment]
                    do throws(Clever.Cloud.Failure) {
                        listed = try cloud.activity(of: application.id)
                    } catch {
                        throw Release.Server.Cause(error.description)
                    }
                    return listed.map { deployment in
                        let state: Release.Server.Deployment.State =
                            switch deployment.state {
                            case .working: .working
                            case .running: .running
                            case .failed(let said): .failed(said)
                            }
                        return .init(id: deployment.id.retag(Release.Server.Deployment.self), commit: deployment.commit, state: state)
                    }
                }
            )
        }
    }
#endif
