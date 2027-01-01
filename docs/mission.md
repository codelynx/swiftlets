# Swiftlets

Swiftlets makes building dynamic websites with Swift as straightforward as organizing HTML files. Each page’s location determines its URL, and each page compiles into its own executable.

If you know Swift, you can build a website using familiar types and functions without learning a separate template language or registering routes by hand.

## A complete home page

Save this as `src/index.swift` to serve it at `/`.

```swift
import Swiftlets

@main
struct HomePage: SwiftletMain {
    let title = "My Website"

    var body: some HTMLElement {
        H1("Hello, World!")
        P("Welcome to my website.")
    }
}
```

Swiftlets supplies the HTML document around the page. Add layout containers and shared components when the content needs them.

## Who it’s for

Swift developers who want to build a website. A portfolio, blog, documentation site or small business website is a good fit.

## Four principles

1. **A file is a page.** Put a page in `src/about.swift` to serve `/about`, or in `src/products/index.swift` to serve `/products/`. Put reusable Swift components in a `shared/` folder so the builder knows they are not pages.
2. **Write Swift, deliver HTML.** Use HTML names for content and SwiftUI names for layout. `Main`, `H1` and `P` give content meaning. `VStack` and `HStack` arrange it. CSS is the primary way to style a site. Swift modifiers offer shortcuts.
3. **Each page is built and run independently.** A request starts the matching program, which reads the request and returns a response. Editing a shared component also affects the pages that use it.
4. **Simple sites stay simple.** Start with one ordinary Swift struct, marked `@main`, and describe its content in `body`. Add reusable components as the site grows.

## Scope

Swiftlets focuses on server-rendered, page-based websites with modest traffic. Starting a program for each dynamic request makes very high request rates and persistent connections, such as live chat, a poor fit.
