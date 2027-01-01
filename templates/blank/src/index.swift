import Swiftlets

@main
struct HomePage: SwiftletMain {
    var title = "Welcome to Swiftlets"

    var body: some HTMLElement {
        VStack(spacing: 16) {
            H1("Welcome to Swiftlets!")
            P("Edit src/index.swift to make this page yours.")
        }
    }
}
