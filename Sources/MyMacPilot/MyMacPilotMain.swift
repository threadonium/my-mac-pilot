import Foundation

@main
struct MyMacPilotMain {
    @MainActor
    static func main() {
        if CommandLine.arguments.contains("--diagnostic-notification-test") {
            let diagnostic = NotificationDiagnostic()
            diagnostic.run()
            withExtendedLifetime(diagnostic) {
                RunLoop.main.run()
            }
            return
        }

        do {
            let agent = try MyMacPilotAgent()
            agent.start()

            // The agent owns the observer and every service for the entire
            // lifetime of the main RunLoop. This is intentional: relying on a
            // temporary local or an unstructured task can work in Debug but be
            // released early in optimized builds.
            withExtendedLifetime(agent) {
                RunLoop.main.run()
            }
        } catch {
            let message = "MyMacPilot failed to start: \(error)\n"
            FileHandle.standardError.write(Data(message.utf8))
            Foundation.exit(EXIT_FAILURE)
        }
    }
}
