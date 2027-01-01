# Build your first Swiftlets site

Build a home page at `/` and an About page at `/about`. Each page is a Swift file. Its location in `src/` determines its URL.

## Install Swiftlets

You’ll need **Swift 6 or later** and **Git** on macOS or Linux. Start in an empty directory. If `swiftlets` is already on your `PATH`, [skip to creating the site](#create-the-site).

```sh
git clone --branch v0.3.0 --depth 1 https://github.com/codelynx/swiftlets.git
./swiftlets/install-cli.sh "$PWD/tools"
export PATH="$PWD/tools:$PATH"
swiftlets --version
```

Keep the `tools/` folder together. It contains the CLI, server, build script, framework sources and starter template. The `export` lasts for this terminal session. See [CLI installation](../reference/cli.md#install) to make it permanent.

## Create the site

Continue in the same terminal. The CLI creates `MyWebsite/` alongside `swiftlets/` and `tools/`.

```sh
swiftlets new MyWebsite
cd MyWebsite
swiftlets build
swiftlets serve
```

Open [your home page](http://127.0.0.1:8080/). You should see **Hello, World!** If port 8080 is busy, run `swiftlets serve --port 8081` and open [the home page on port 8081](http://127.0.0.1:8081/). Use that port throughout the walkthrough.

Leave the server running. Open `MyWebsite/src/index.swift` in your editor. The CLI created this complete page for you.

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

Swiftlets puts the title in the browser tab and renders the heading and paragraph inside the document body. The server runs the compiled page each time someone visits `/`.

## Add an About page

Create `MyWebsite/src/about.swift` next to `index.swift` and save the following code.

```swift
import Swiftlets

@main
struct AboutPage: SwiftletMain {
    let title = "About"

    var body: some HTMLElement {
        H1("About this site")
        P("Each page is a Swift program.")
        A(href: "/", "Back home")
    }
}
```

In `src/index.swift`, add this line immediately after `P("Welcome to my website.")` inside `body`.

```swift
A(href: "/about", "About")
```

## Rebuild and follow the links

Open a second terminal in `MyWebsite/`. Run the CLI from the adjacent `tools/` folder so you don’t need to set `PATH` again.

```sh
../tools/swiftlets build
```

If you used an existing installation, run `swiftlets build` instead.

Refresh [the home page](http://127.0.0.1:8080/), click **About** and check that `/about` shows **About this site**. Click **Back home** to return to `/`.

The build created `bin/about`, the page program, and `web/about.webbin`, the marker the server looks for when you visit `/about`. You don’t need to register the route. To serve both `/about` and `/about/` in a new site, use `src/about/index.swift` instead of `src/about.swift`.

After a Swift edit, rebuild and refresh. For CSS edits, just refresh. Stop the server with **Ctrl+C** in the first terminal when you finish.

## Next steps

- [Share a menu and footer across both pages](../reference/cli.md#share-a-page-layout).
- [Add a stylesheet](../reference/cli.md#share-stylesheets).
- [Read a name from the URL](../../../README.md#add-a-page-that-responds-to-a-request) to make a page respond to its visitor.
