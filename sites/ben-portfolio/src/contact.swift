// src/contact.swift
import Swiftlets

@main
struct ContactPage: SwiftletMain {
    @FormValue("name") var visitorName: String?
    @FormValue("email") var email: String?
    @FormValue("message") var message: String?
    @Cookie("theme", default: "light") var theme: String?
    @Query("set-theme") var newTheme: String?

    var title = "Contact Ben"

    var body: ResponseBuilder {
        // Handle theme toggle
        let currentTheme = newTheme ?? theme ?? "light"

        // Show thank you message if form submitted
        if let name = visitorName, let msg = message {
            return ResponseWith {
                VStack(spacing: 20) {
                    H1("Thanks, \(name)! 🎉")
                    P("I received your message:")
                    BlockQuote {
                        Text(msg)
                    }
                    .style("border-left", "4px solid #007bff")
                    .style("padding-left", "20px")
                    Link(href: "/contact", "Send another message")
                }
            }
            .cookie("theme", value: currentTheme)
        }

        // Show the form
        return ResponseWith {
            VStack(spacing: 30) {
                H1("Get in Touch")

                // Theme toggle
                P("Current theme: \(currentTheme)")
                HStack(spacing: 10) {
                    Link(href: "/contact?set-theme=light", "☀️ Light")
                    Link(href: "/contact?set-theme=dark", "🌙 Dark")
                }

                // Contact form
                Form(action: "/contact", method: "POST") {
                    Input(type: "text", name: "name", placeholder: "Your name")
                        .attribute("required", "true")
                    Input(type: "email", name: "email", placeholder: "Your email")
                        .attribute("required", "true")
                    TextArea(name: "message", placeholder: "Your message")
                        .attribute("required", "true")
                        .attribute("rows", "5")
                    Button("Send Message", type: "submit")
                        .class("btn btn-primary")
                }
            }
        }
        .cookie("theme", value: currentTheme)
        .contentType("text/html; charset=utf-8")
    }
}
