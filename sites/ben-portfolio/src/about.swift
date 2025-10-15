// src/about.swift
import Swiftlets

@main
struct AboutPage: SwiftletMain {
    var title = "About Ben"

    var body: some HTMLElement {
        VStack(spacing: 30) {
            H1("About Me")
            P("I've been building iOS apps for 5 years...")

            // Add navigation
            Nav {
                Link(href: "/", "Home")
                Link(href: "/about", "About")
                Link(href: "/project", "Projects")
            }
        }
    }
}
