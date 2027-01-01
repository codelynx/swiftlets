import Swiftlets

@main
struct HomePage: SwiftletMain {
    let title = "My Website"

    var body: some HTMLElement {
        H1("Hello, World!")
        P("Welcome to my website.")
    }
}
