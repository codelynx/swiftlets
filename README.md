# Swiftlets

![Swiftlets — What if your website were built with Swift?](articles/covers/dev.png)

**Build a website in Swift, one page at a time.** Put a page in `src/hello.swift` and visit `/hello`. Write HTML with Swift expressions, use ordinary `if` and `for` statements, and share a menu across pages with a Swift component.

[日本語](README-JA.md) · [Get started](#get-started) · [CLI guide](docs/guides/reference/cli.md) · [Release notes](https://github.com/codelynx/swiftlets/releases/tag/v0.3.0) · [Our mission](docs/mission.md)

## A complete home page

This is the entire `src/index.swift` that the CLI creates for you.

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

Swiftlets puts the title in the browser tab and renders the following HTML inside `<body>`.

```html
<h1>Hello, World!</h1><p>Welcome to my website.</p>
```

## Get started

You’ll need **Swift 6 or later** and **Git** on macOS or Linux. Start in an empty directory. The installer builds the tools from the v0.3.0 release and puts them in a new `tools/` folder alongside the checkout.

```sh
git clone --branch v0.3.0 --depth 1 https://github.com/codelynx/swiftlets.git
./swiftlets/install-cli.sh "$PWD/tools"
export PATH="$PWD/tools:$PATH"
swiftlets --version
swiftlets new MyWebsite
cd MyWebsite
swiftlets build
swiftlets serve
```

Open [localhost on port 8080](http://127.0.0.1:8080/). If that port is busy, run `swiftlets serve --port 8081` and use port 8081 in the examples below. Stop the server with **Ctrl+C**.

The `export` applies to this terminal session. To keep the CLI available, add the absolute path of your `tools/` folder to your shell’s `PATH`. Keep the folder together and leave Swift installed to compile your pages.

## Add a page that responds to a request

Save this as `MyWebsite/src/hello.swift`, alongside `index.swift`.

```swift
import Swiftlets

@main
struct HelloPage: SwiftletMain {
    let title = "Greeting"
    @Query("name") var name: String?

    var body: some HTMLElement {
        if let name, !name.isEmpty {
            H1("Hello, \(name)!")
        } else {
            H1("Hello!")
        }
        A(href: "/", "Home")
    }
}
```

With the server running, open a second terminal in `MyWebsite/` and run `../tools/swiftlets build`. Refresh the browser after each build. Swift edits require a rebuild. CSS edits need only a refresh.

| Visit | Heading |
| --- | --- |
| [`/hello`](http://127.0.0.1:8080/hello) | Hello! |
| [`/hello?name=Kaz`](http://127.0.0.1:8080/hello?name=Kaz) | Hello, Kaz! |
| [`/hello?name=A%26B`](http://127.0.0.1:8080/hello?name=A%26B) | Hello, A&B! |

The path selects the page. The query supplies the name. You can change the name on every request without rebuilding.

## How a file becomes a page

| File you write | URL | Purpose |
| --- | --- | --- |
| `src/index.swift` | `/` | Home page |
| `src/hello.swift` | `/hello` | Greeting page |
| `src/about/index.swift` | `/about/` or `/about` | A page with room for nested pages |
| `src/shared/SiteLayout.swift` | None | Shared Swift code |
| `web/site.css` | `/site.css` | Static stylesheet |

**At build time**, Swiftlets compiles each page with the framework and the shared sources in scope. For `hello.swift`, it writes the executable `bin/hello` and a route marker at `web/hello.webbin`. Each page can have its own `@main` because each is a separate program.

**At request time**, the server checks the marker, starts `bin/hello`, passes it the request and sends the resulting HTML to the browser. The Swift source and executable stay outside the web root. Static files such as CSS are served directly.

To share navigation, put a component in `src/shared/` and use it as `SiteHeader()` in each page. The component runs inside the page program. Editing it rebuilds the pages in its folder scope. See [how to share a layout and stylesheet](docs/guides/reference/cli.md#share-a-page-layout).

## Learn by building

Both tutorials build a two-page site with a form, shared navigation and CSS. They also show what the server sends to a page program.

- **English · DEV Community** — [Swiftlets: What if your website were built with Swift?](https://dev.to/codelynx/swiftlets-what-if-your-website-were-built-with-swift-89j)
- **日本語 · Qiita** — [HTMLファイルを書くように、SwiftでWebサイトを構築](https://qiita.com/codelynx/items/6c75aa2f37febaa4f53b)

The tutorials pin an earlier commit for reproducibility. The quick start above installs v0.3.0.

Try the [Route Guide](sites/route-guide/) to explore how paths map to files. Stop the first server, then run these commands from `MyWebsite/` in the terminal where you set `PATH`.

```sh
cd ../swiftlets/sites/route-guide
swiftlets build
swiftlets serve
```

Open [the guide](http://127.0.0.1:8080/) and compare `/guide` with `/guide/`. For a larger example, browse the [showcase source](sites/swiftlets-site/src/).

## When to use Swiftlets

Swiftlets is designed for page-based sites such as portfolios, blogs and documentation. Starting a program per dynamic request adds overhead at high traffic volumes. Long-lived connections such as chat are a poor fit.

> [!WARNING]
> **v0.3.0 is for local development and evaluation.** Production capacity, deployment and rollback checks are still pending. APIs may change before 1.0.

## Contributing

From the Swiftlets checkout, run `swift build` and `swift test`. The [test scripts](tools/README.md) cover HTTP behavior, [route limits](docs/design/proposals/route-limits-and-cleanup.md) and the installed CLI. See the [changelog](CHANGELOG.md) for recent changes.

Swiftlets is released under the [MIT License](LICENSE). The project was inspired by [Ignite](https://github.com/twostraws/Ignite) by Paul Hudson.
