# Swiftlets CLI

## Install

Use Swift 6 or later on macOS or Linux. Keep the Swift toolchain installed to compile pages. Install Git for the default repository initialization, or pass `--skip-git` to `new`.

From the Swiftlets checkout, choose a new directory. The installer builds the tools in release mode and refuses to merge with an existing installation.

```sh
./install-cli.sh "$HOME/Swiftlets Tools"
export PATH="$HOME/Swiftlets Tools:$PATH"
```

Add the export to your shell profile to use the CLI in future sessions. Move the whole folder together and update PATH if you relocate it. It contains both executables, the site builder, framework sources and starter template.

```text
Swiftlets Tools/
├── swiftlets
├── swiftlets-server
├── build-site
├── Sources/Swiftlets/
└── templates/blank/
```

## Create a site

Run these commands in an empty working directory outside the checkout.

```sh
swiftlets new "My Website"
cd "My Website"
swiftlets build
swiftlets serve
```

Open <http://127.0.0.1:8080/>. Edit `src/index.swift`, run `swiftlets build` from another terminal in the site directory and refresh the browser. Stop the server with Ctrl+C.

## Commands

- `swiftlets new <directory>` creates a new site and initializes Git. The only template is `blank`. Use `--skip-git` to omit Git initialization.
- `swiftlets init` creates the same starter in the current directory without initializing Git. It checks all three destinations before writing. `--force` replaces `src/index.swift`, `README.md` and `.gitignore`. Back up any edits first.
- `swiftlets build` builds the current site. Use `swiftlets build docs/index` to select one route. `--clean` removes generated outputs before rebuilding, `--verbose` shows compiler details and `--release` enables optimization.
- `swiftlets serve [directory]` starts the sibling server. Default host is `127.0.0.1`, port 8080. Use `--host`, `--port`, `--debug` or `--quiet` as needed. When running from a SwiftPM checkout, `--release` selects its release server. Serving never builds the site.

## Site files

Put pages in `src/`. For example, `src/news/index.swift` serves `/news/`. Put shared components in `src/shared/` or a section's own `shared/` folder. The builder includes shared files from the page's directory and its ancestors. Place public images and styles in `web/`.

Both build commands use `build-site`. The builder writes executables to `bin/`, route markers to `web/` and private records to `.build/swiftlets-routes/`. Run a full build after deleting or moving pages. Keep the build records so cleanup can identify the files it generated. To remove generated routes without rebuilding, run `build-site . --clean`.

A matching binary and marker from the older builder can be adopted by rebuilding a page that still has source. If only the marker and source remain, the builder recognizes a single line of 32 hexadecimal characters as a generated marker and rebuilds the page. Review any older orphaned files manually. The builder leaves unrecorded files alone during cleanup.

### Share a page layout

Reserve `shared/` for reusable code. Put Swift files directly inside it. The builder also skips pages named `Components.swift` at any depth and includes the legacy `src/Components.swift` in every page. Editing a shared file makes every page in its scope eligible for recompilation, even if a particular page never calls it.

For a common menu and footer, create `src/shared/SiteLayout.swift` as an ordinary component.

```swift
import Swiftlets

struct SiteLayout<Content: HTMLElement>: HTMLComponent {
    @HTMLBuilder var content: Content

    var body: some HTMLElement {
        Header {
            Nav {
                A(href: "/", "Home")
                A(href: "/about", "About")
            }
        }
        Main { content }
        Footer { P("My Website") }
    }
}
```

Use the layout explicitly on each page that needs it. For example, save this as `src/about.swift` and wrap the home page’s heading and paragraph in the same way.

```swift
import Swiftlets

@main
struct AboutPage: SwiftletMain {
    let title = "About"

    var body: some HTMLElement {
        SiteLayout {
            H1("About")
            P("Welcome to my website.")
        }
    }
}
```

Run `swiftlets build` from the site directory to rebuild both pages. Each page executable renders its own menu, content and footer in a single process.

### Share stylesheets

Put the CSS file in `web/guide.css`. Pages that conform to this site protocol inherit the stylesheet.

```swift
import Swiftlets

protocol GuidePage: SwiftletMain {}

extension GuidePage {
    var stylesheets: [String] { ["/guide.css"] }
}
```

Swiftlets writes a link for each URL in the document head, in the order listed. The default list is empty. A page’s own list replaces the shared one. To keep the shared stylesheet and add a page stylesheet, declare `let stylesheets = ["/guide.css", "/about.css"]` on the page.

Like `title` and `meta`, `stylesheets` has no effect on `ResponseBuilder` pages because they supply their own complete HTML.
