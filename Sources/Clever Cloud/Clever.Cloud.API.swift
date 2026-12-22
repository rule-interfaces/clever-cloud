public import Interface
public import Path
public import Process
public import Process_Interface

extension Clever.Cloud {
    @Interface(inputConformances: ["Swift.Sendable"])
    public struct API: API.Interface, Sendable {
        public protocol Interface {
            func link(_ application: Clever.Cloud.Application, in folder: Path::Path) throws(Clever.Cloud.Failure)

            func deploy(from folder: Path::Path) -> Swift.String

            func activity(of application: Clever.Cloud.Application.ID) throws(Clever.Cloud.Failure) -> [Clever.Cloud.Deployment]
        }
    }
}

extension Clever.Cloud.API {
    public static func process(_ program: Process.Program) -> Self {
        Self(
            link: { input throws(Clever.Cloud.Failure) in
                let linked = program.run(
                    ["clever", "link", input.application.id.underlying, "--alias", input.application.name.underlying],
                    in: input.folder
                )
                guard linked.succeeded else { throw Clever.Cloud.Failure(linked) }
            },
            deploy: { input in
                let deployed = program.run(
                    ["clever", "deploy", "--force", "--quiet", "--exit-on", "deploy-start", "--same-commit-policy", "rebuild"],
                    in: input.folder
                )
                return deployed.said + (deployed.succeeded ? "" : "\n\(deployed.exit)")
            },
            activity: { input throws(Clever.Cloud.Failure) in
                let listed = program.run(["clever", "activity", "--app", input.application.underlying, "--format", "json"])
                guard listed.succeeded else { throw Clever.Cloud.Failure(listed) }
                guard let deployments = Clever.Cloud.Deployment.listed(listed.output) else {
                    throw Clever.Cloud.Failure("clever activity answered no list of deployments:\n\(listed.said)")
                }
                return deployments
            }
        )
    }
}
