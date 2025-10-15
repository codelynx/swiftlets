// src/index.swift
import Swiftlets

@main
struct HomePage: SwiftletMain {
    var title = "Ben's Portfolio"

    var body: some HTMLElement {
        VStack(spacing: 20) {
            H1("Hello, I'm Ben! 👋")
            P("iOS Developer. Swift Enthusiast.")
        }
    }
}
