// src/project.swift
import Swiftlets

@main
struct ProjectPage: SwiftletMain {
    @Query("id") var projectId: String?
    @Query("highlight") var shouldHighlight: String?

    var title: String {
        "Project: \(projectId ?? "Unknown")"
    }

    var body: some HTMLElement {
        Container {
            If(projectId == "weatherapp") {
                ProjectDetail(
                    name: "WeatherApp",
                    description: "iOS weather app with CoreML predictions",
                    tech: ["Swift", "CoreML", "SwiftUI"]
                )
            }
            If(projectId == "taskmanager") {
                ProjectDetail(
                    name: "TaskManager",
                    description: "Productivity app with CloudKit sync",
                    tech: ["Swift", "CloudKit", "Combine"]
                )
            }

            // Highlight section if requested
            If(shouldHighlight == "yes") {
                Div {
                    P("⭐ Featured Project!")
                        .style("background", "#fff3cd")
                        .style("padding", "10px")
                }
            }
        }
    }
}

@HTMLBuilder
func ProjectDetail(name: String, description: String, tech: [String]) -> some HTMLElement {
    VStack(spacing: 20) {
        H2(name)
        P(description)
        UL {
            ForEach(tech) { technology in
                LI(technology)
            }
        }
    }
}
