---
title: "Swiftlets: What if your website were built with Swift?"
published: false
tags: swift, webdev, tutorial, beginners
---

> **[Swiftlets on GitHub](https://github.com/codelynx/swiftlets)** · [Quick start](https://github.com/codelynx/swiftlets#get-started)

**Have you ever wondered what it would be like to build a website in Swift, using a DSL that feels like SwiftUI?**

Picture a page with a heading, a few paragraphs and a list of recent articles. You could write the heading as `H1("Recent articles")`, use a Swift `for` loop to list the articles and put the navigation menu in a reusable `SiteHeader()` component.

That’s how I wanted to *write* a page. I also wanted to keep something I like about building a website with plain HTML. You can often tell where a page lives just by looking at its URL.

## What if index.html were index.swift?

Take a small site with an About page at `/about/`. With plain HTML, I’d put the page in `about/index.html`. Now imagine replacing that file with `about/index.swift`. What should happen when a browser asks for it?

One possibility is to run the Swift code at build time and save the HTML. That works well for an About page. But suppose I want the page to greet a visitor by the name they just entered in a form. When I build the site, I don’t know that name yet.

So I wanted to try a different division of work. **Compile the page when I build the site. Run it when the request arrives.**

That’s the idea behind [Swiftlets](https://github.com/codelynx/swiftlets), a server-side Swift framework for building dynamic websites one page at a time. The file’s location gives the page its URL. The Swift program decides what HTML to send back.

## Static HTML, traditional CGI and Swiftlets

Imagine three servers configured to handle the same URL, `/hello`. Each serves a greeting. What comes back when the browser sends `GET /hello?name=Kaz`?

```mermaid
flowchart LR
    A["Static HTML<br/>Read hello.html"] --> X["Hello!"]
    B["CGI<br/>Run hello.cgi"] --> Y["Hello, Kaz!"]
    C["Swiftlets<br/>Run bin/hello"] --> Y
```

The static server returns the HTML already in the file. In the other two cases, a program reads the name from the request and writes a personalized greeting.

Swiftlets borrows the idea of starting a program per request from CGI. You can write a CGI program in Swift, too. What Swiftlets adds is a convention that connects the source file, the build and the URL. Put a page in `src/hello.swift`, run the build, and the server knows which executable to launch for `/hello`.

## From a URL to a greeting

Open `/hello?name=Kaz`. The server uses `/hello` to choose the page. The page uses `name=Kaz` to choose the greeting.

```mermaid
flowchart TD
    B["Browser"] -->|"GET /hello?name=Kaz"| S["Swiftlets server<br/>Find the page for /hello"]
    S -->|"Start the program<br/>and pass the request"| P["bin/hello<br/>Use the name<br/>to generate HTML"]
    P -->|"Status, headers, HTML"| R["Swiftlets server"]
    R -->|"200 OK + HTML"| U["Browser"]
```

The browser displays **Hello, Kaz!** The build created `bin/hello` from `src/hello.swift` before the request arrived.

Here’s a complete `src/index.swift` for the home page.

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

The interesting part is what happens when you add a second file with its own `@main`. In a typical Swift executable, two entry points would be a problem. **Swiftlets builds two executables.** The HTTP server decides which one to run when a request arrives.

Let’s build a site small enough to see the whole mechanism. A visitor enters a name on `/`. A second page at `/hello` greets them. Both pages share a menu and CSS. We’ll follow one request all the way from the address bar to the running program, then try a release build on a private host.

## Start with a page you can run

Use macOS or Linux with Swift 6 or later and Git. From an empty working directory, install the CLI and create the site. The checkout pins [the version used here](https://github.com/codelynx/swiftlets/tree/f07f6757e332c962914f5a1f4ff8c77b7023f85d).

```sh
git clone --branch develop https://github.com/codelynx/swiftlets.git
git -C swiftlets checkout --detach f07f6757e332c962914f5a1f4ff8c77b7023f85d
./swiftlets/install-cli.sh "$PWD/tools"
export PATH="$PWD/tools:$PATH"
swiftlets new Greetings
cd Greetings
swiftlets build
swiftlets serve
```

If port 8080 is busy, run `swiftlets serve --port 8081` and use 8081 in the local URLs below.

Open [the home page](http://127.0.0.1:8080/). The CLI generated the code above in `src/index.swift`. Compare it with the page source in your browser. Inside the body, you’ll see:

```html
<h1>Hello, World!</h1><p>Welcome to my website.</p>
```

Press Ctrl+C to stop the server while we add the second page. Stay in `Greetings` for the rest of the example.

## How the HTML DSL works

A *domain-specific language*, or DSL, gives you a vocabulary for a particular job. Here the vocabulary is HTML, and the grammar is Swift.

`H1("Hello, World!")` constructs a Swift value. The `body` requirement uses a Swift result builder named `HTMLBuilder`. The compiler turns the sequence of expressions into calls that combine those values. When the page runs, the combined value renders the heading and paragraph in order. Swiftlets supplies the surrounding document and puts `title` in the head.

If you know SwiftUI, the shape of the code will feel familiar. Choose `H1`, `P`, `Nav` and `Main` for what the content means. Use CSS for presentation. A visitor can read the resulting HTML with JavaScript disabled.

## How folders map to URLs

We’ll write four files inside `Greetings`. The arrows point to the three URLs a visitor can open.

```mermaid
flowchart LR
    Home["src/index.swift"] --> U1["/"]
    Hello["src/hello.swift"] --> U2["/hello"]
    CSS["web/site.css"] --> U3["/site.css"]
    Layout["src/shared/<br/>SiteLayout.swift"] -.- Private["Shared code<br/>No URL"]
    classDef url fill:#d9f5ec,stroke:#207961,color:#123b30
    class U1,U2,U3 url
```

Visiting `/hello` returns the HTML produced by the program built from `hello.swift`. The Swift source and shared layout stay private. The browser fetches the CSS file directly from `web/`.

## Give both pages the same menu

Create the directories with `mkdir -p src/shared web`. Save this as **`src/shared/SiteLayout.swift`**.

```swift
import Swiftlets

protocol SitePage: SwiftletMain {}

extension SitePage {
    var stylesheets: [String] { ["/site.css"] }
}

struct SiteLayout<Content: HTMLElement>: HTMLComponent {
    @HTMLBuilder var content: Content

    var body: some HTMLElement {
        Header {
            Nav {
                A(href: "/", "Home")
                A(href: "/hello", "Hello")
            }
        }
        Main { content }
    }
}
```

There are two separate decisions here. Adopting `SitePage` puts a stylesheet link in the document head. Writing `SiteLayout { … }` puts navigation and a main region in the body. A page can share the typography and still choose a different layout.

The generic `Content` is whatever HTML the caller supplies. With `@HTMLBuilder`, it can be a sequence of elements. You can use the layout like any other component without implementing a custom renderer.

Save this as **`web/site.css`**.

```css
body { max-width: 38rem; margin: 3rem auto; padding: 0 1rem; font: 1.1rem/1.6 system-ui; }
nav { display: flex; gap: 1rem; border-bottom: 1px solid #bbb; padding-bottom: 1rem; }
a { color: #00665d; }
input, button { font: inherit; margin: .3rem; }
```

## Connect two independent programs

Replace **`src/index.swift`** with a form.

```swift
import Swiftlets

@main
struct HomePage: SitePage {
    let title = "What’s your name?"

    var body: some HTMLElement {
        SiteLayout {
            H1("What’s your name?")
            Form(action: "/hello", method: "GET") {
                Label("Name", for: "name")
                Input(name: "name").id("name")
                Button("Say hello", type: "submit")
            }
        }
    }
}
```

Create **`src/hello.swift`** to handle the destination.

```swift
import Swiftlets

@main
struct HelloPage: SitePage {
    let title = "Greeting"
    @Query("name") var name: String?

    var body: some HTMLElement {
        SiteLayout {
            if let name, !name.isEmpty {
                H1("Hello, \(name)!")
            } else {
                H1("Hello!")
            }
            A(href: "/", "Try another name")
        }
    }
}
```

Run `swiftlets build` and then `swiftlets serve`. Open [the form](http://127.0.0.1:8080/) and enter `A&B`.

Three things are worth inspecting:

1. **Address bar.** The browser sends `/hello?name=A%26B`. The input’s `name` is the key that `@Query("name")` reads.
2. **Page source.** The heading contains `A&amp;B`. The text renderer escapes the ampersand for HTML.
3. **Screen.** The visitor sees **Hello, A&B!** The two encodings served different jobs along the way.

Try [opening the destination directly](http://127.0.0.1:8080/hello). The same program handles a missing name using ordinary Swift control flow. Use sample names here. A GET form puts the submitted value in the URL.

## What did the build produce?

Open another terminal in `Greetings` and run `ls src bin web`.

| URL | Source | Generated executable | Generated route marker |
| --- | --- | --- | --- |
| `/` | `src/index.swift` | `bin/index` | `web/index.webbin` |
| `/hello` | `src/hello.swift` | `bin/hello` | `web/hello.webbin` |
| `/site.css` | `web/site.css` | — | — |

### Why does one page need three files?

Follow the name `hello` across the three directories. You edit one file, the server looks for another, and the operating system runs the third.

- **`src/hello.swift` is the source code.** This is where you change the greeting or decide what to do with an empty name. Until you rebuild, the server keeps running the last compiled version.
- **The server looks for `web/hello.webbin`.** Despite the extension, this marker is a short text file. Its presence tells the server to look for an executable at the same relative path under `bin/`. The server derives that path from the route, so the marker doesn’t need to contain a filename.
- **The operating system runs `bin/hello`.** This is the compiled program, with no filename extension. The server starts it for each request and passes it the visitor’s input. The browser receives the HTML the program generates.

**One source file, two build outputs**

```mermaid
flowchart TD
    subgraph Build["Building a page"]
        A["src/hello.swift"] -->|"swiftlets build"| F["Marker: web/hello.webbin<br/>Program: bin/hello"]
    end
    subgraph Request["Handling a request"]
        S["Swiftlets server<br/>GET /hello"] --> M["Check for<br/>web/hello.webbin"]
        M --> E["Run bin/hello"]
        E --> R["Return HTML to the browser"]
    end
    F ~~~ S
```

At build time, one page produces two files. At request time, the server first checks for the marker, then launches the executable.

Curious about the marker? Try these commands inside `Greetings`.

```sh
cat web/hello.webbin
file bin/hello
```

The first prints 32 hexadecimal characters. That’s a checksum of the executable calculated at build time. The builder uses it to detect changes to generated files. The server checks for the marker’s presence without verifying the checksum on each request. The second command identifies the native executable format, typically Mach-O on macOS or ELF on Linux.

In this example, if either the marker or the executable is missing, `/hello` returns 404. Even though the marker lives in `web/`, asking the server for `/hello.webbin` also returns 404. The URL to put in your links is **`/hello`**.

### Why not look directly in bin/?

If `/hello` always runs `bin/hello`, could we skip the marker? Yes, if we agreed that every executable under `bin/` was a web page.

To see what that decision would mean, imagine putting a maintenance tool called `bin/reindex` beside your pages. Its job is to rebuild the article index. What happens when someone visits `/reindex`?

| Routing rule | Result |
| --- | --- |
| Treat every executable in `bin/` as a page | The request starts the maintenance tool. |
| Current Swiftlets, with no `web/reindex.webbin` | The server returns 404 if no other route matches. |

The marker separates **which programs exist** from **which programs a URL can launch**. The builder creates the markers automatically. The trade-off is that you need to keep each marker together with its executable when you deploy.

A marker selects a route. It doesn’t decide who may use it. Keep maintenance tools outside the site and handle access control separately.

### Compiling one page at a time

For each page, the CLI runs `swiftc` on that page, the framework sources and any shared files in scope. Each page is a separate compilation, so each can have its own `@main`.

### How two pages become two executables

```mermaid
flowchart TD
    Home["src/<br/>index.swift"] --> C1["swiftc<br/>Home"]
    Shared["Shared<br/>sources"] --> C1 --> Index["bin/index"]
    Shared --> C2["swiftc<br/>Greeting"]
    Hello["src/<br/>hello.swift"] --> C2 --> Greeting["bin/hello"]
    classDef output fill:#d9f5ec,stroke:#207961,color:#123b30
    class Index,Greeting output
```

The shared sources include the Swiftlets framework and `src/shared/SiteLayout.swift`. Follow their arrows and you reach both executables. Follow them from `src/hello.swift` and you reach only `bin/hello`. That’s why changing the greeting alone leaves the home page untouched.

A shared menu is ordinary code in each executable. Calling it starts no extra process. The trade-off shows up when you edit it.

**Try the following experiment** while the server stays up. From the second terminal, use `../tools/swiftlets build` after each Swift edit.

| Edit | Expected result |
| --- | --- |
| Change the greeting in `src/hello.swift` | One page rebuilt, one skipped |
| Change a menu label in `src/shared/SiteLayout.swift` | Both pages rebuilt |
| Change the link color in `web/site.css` | Refresh the browser directly |

The builder tracks files by folder scope. A file in `src/shared/` affects every page, even one that doesn’t call it. A file in `src/articles/shared/` would affect just the articles subtree. This is useful when a site grows beyond two pages.

## How the server and the page exchange JSON

The server sends the request to the program’s standard input and reads the response from its standard output. Both messages are JSON. In a Swift page, `SwiftletMain` handles this exchange for you. That’s why the greeting page can read the name with just `@Query("name")`.

When you open `/hello?name=Kaz`, the server writes a JSON object like this to the standard input of `bin/hello`. I’ve formatted it and kept just one HTTP header.

```json
{
  "method": "GET",
  "url": "/hello?name=Kaz",
  "headers": {
    "host": "127.0.0.1:8080"
  },
  "body": null,
  "context": {
    "routePath": "/hello",
    "resourcePaths": [],
    "storagePath": "."
  }
}
```

Notice that `url` still contains the name, while `context.routePath` is just `/hello`. The greeting needs the former. A menu highlighting the current page can use the latter.

This GET request has no body, so `body` is `null`. When a request carries a body, the server encodes those bytes as a Base64 string.

The page writes one JSON object to standard output. Here’s a response with the HTML shortened to just the heading.

```json
{
  "status": 200,
  "headers": {
    "Content-Type": "text/html; charset=utf-8"
  },
  "body": "<h1>Hello, Kaz!</h1>"
}
```

The server turns `status` and `headers` into the HTTP status and headers. It sends the string in `body` directly as the response body. That’s the HTML you see in View Source.

### Could Python answer the same request?

Here’s a small experiment. Replace just the greeting program with Python 3. Now we can see the work that `SwiftletMain` usually does for us.

```python
#!/usr/bin/env python3
import html
import json
import sys
from urllib.parse import parse_qs, urlsplit

request = json.load(sys.stdin)
query = parse_qs(urlsplit(request["url"]).query)
name = query.get("name", [""])[-1]
greeting = f"Hello, {html.escape(name)}!" if name else "Hello!"

json.dump({
    "status": 200,
    "headers": {"Content-Type": "text/html; charset=utf-8"},
    "body": f"<h1>{greeting}</h1>"
}, sys.stdout)
```

In an empty scratch folder, save the request above as `request.json` and the script as `hello.py`. Run `python3 hello.py < request.json`. If you try a name like `こ`, you’ll see `\u3053` in the terminal. A JSON decoder reads it as the same character.

Standard output belongs to the JSON response, so send diagnostics to standard error. The script also takes responsibility for escaping the name before inserting it into HTML.

This experiment demonstrates the server’s input and output contract. The site builder discovers Swift pages. To run a different language through the server, you’d need to supply an executable, its matching `.webbin` marker and any required runtime yourself.

I tried this with the installed Swiftlets server on macOS. In a separate test site, I made the script executable at `bin/hello` and supplied `web/hello.webbin`. A request to `/hello?name=Kaz` returned HTTP 200 and `<h1>Hello, Kaz!</h1>`.

### Could each page use a different language?

Imagine keeping the home page in Swift and replacing just the greeting with Python. The server selects one program for each dynamic request. Each program reads request JSON from standard input and writes response JSON to standard output.

```mermaid
flowchart LR
    S["Swiftlets<br/>server"] -->|"/"| W["Swift<br/>bin/index"]
    S -->|"/hello"| P["Python<br/>bin/hello"]
    S -.->|"/chart"| C["C++<br/>bin/chart"]
    S -.->|"/search"| R["Rust<br/>bin/search"]
```

The solid lines show Swift and Python, each tested in a separate site. The dotted lines show how C++ and Rust could fit if their executables implemented the same contract. I haven’t tested those two languages.

### So why Swift?

A C++ program could follow the same contract. That brings me back to the opening question. What would it feel like to write a web page the way I write a SwiftUI view?

If you’ve written `VStack { Text("Recent articles") }` in SwiftUI, you can probably read `Main { H1("Recent articles") }` in Swiftlets. The browser gets `<main><h1>Recent articles</h1></main>`.

The resemblance is in how Swift lets you nest expressions. A `VStack` arranges views vertically. A `Main` identifies the primary content of an HTML document. SwiftUI plays no part in rendering the page. Other languages can support similar DSLs too. What appeals to me about Swift is that I can use the same syntax I already know from SwiftUI and still see the structure of the HTML.

### Write the HTML structure once and let Swift repeat it

Remember the list of recent articles from the opening example? Let’s build it with two links.

**Save a copy of `src/index.swift` outside the site first.** This experiment temporarily replaces the menu and name form. Replace just the `body` property in `HomePage` with this code.

```swift
var body: some HTMLElement {
    let articles = [
        (title: "Getting started with Swiftlets", url: "/articles/first"),
        (title: "Building a shared menu", url: "/articles/menu")
    ]

    Main {
        H1("Recent articles")
        for article in articles {
            P {
                A(href: article.url, article.title)
            }
        }
    }
}
```

From the second terminal in `Greetings`, run `../tools/swiftlets build` and reload the home page. Here’s the resulting HTML with indentation added. The links are examples, so their destination pages don’t exist yet.

```html
<main>
    <h1>Recent articles</h1>
    <p>
        <a href="/articles/first">Getting started with Swiftlets</a>
    </p>
    <p>
        <a href="/articles/menu">Building a shared menu</a>
    </p>
</main>
```

You can follow the nesting from `Main` down to `A` in both versions. The difference is in the repetition. We wrote `P` and `A` once inside a Swift `for` loop. The result builder combines the output of each iteration, giving us one paragraph and link per article.

**Restore your saved copy of `src/index.swift`** and run `../tools/swiftlets build` again. Reload the home page and check that the menu and name form are back before continuing.

### Serving CSS and saving data

What happens when the browser requests `/site.css`? The server finds the static file in `web/` and returns it directly. No page program runs for that request.

One consequence is easy to miss. A Swift variable in your page disappears when that page process exits. If tomorrow’s request needs today’s data, you need persistent storage.

## From your laptop to a private Linux host

A Swiftlets site needs a server that can run the compiled pages. Uploading just `web/` to a static host would leave the programs behind.

For a private rehearsal, install the same Swift toolchain and CLI version on the target using the first four installation commands above. Copy your site’s `src/` and public assets into a fresh `Greetings/` there. For this example the only asset is `web/site.css`. Leave generated markers, `bin/` and `.build/` on the original machine. Building on the target gives you executables for its operating system and CPU.

From the target’s working directory, with the installed CLI on PATH:

```sh
cd Greetings
swiftlets build --release
swiftlets serve --host 127.0.0.1 --port 8080
```

In a second terminal on that host, check both paths:

```sh
curl -fsS 'http://127.0.0.1:8080/hello?name=Kaz'
curl -fsS 'http://127.0.0.1:8080/site.css'
```

Look for the greeting and the CSS rules. The service account needs permission to run the binaries and create the site’s `var/` working directories. Stop the preview with Ctrl+C.

This is a loopback test. **Public deployment remains on hold.** The project still needs target-host capacity checks and a verified production deployment and rollback procedure.

### Where a reverse proxy fits

One possible deployment would put nginx and Swiftlets on the same Linux host. The arrows trace incoming requests.

```mermaid
flowchart TD
    B["Browser"]
    subgraph Host["Proposed Linux host"]
        direction TB
        N["nginx"] -->|"HTTP · 127.0.0.1:8080"| S["Swiftlets server"]
        S -->|"/hello"| H["bin/hello"]
        S -->|"/site.css"| F["web/site.css"]
    end
    B -->|"HTTPS · 443"| Host
```

The earlier `curl` commands went straight to the Swiftlets server in the middle of the diagram. In this proposed setup, nginx accepts HTTPS connections from browsers and forwards requests to Swiftlets over the host’s loopback interface.

For `/hello`, Swiftlets starts `bin/hello`. For `/site.css`, it reads the file directly. Both responses travel back through nginx to the browser. The private rehearsal didn’t configure or test nginx or HTTPS.

## Would I use it for every site?

A journal is a good test for this idea. An article can live at `src/articles/first.swift`, share a menu and have a URL you can predict. For a static page whose content stays the same, serving an HTML file directly costs less. If you expect sustained high traffic or long-lived chat connections, account for the cost of starting a process per dynamic request.

For a small site, the question I keep coming back to is much simpler. If I want to add an About page, how much of the application do I need to understand? Create `src/about/index.swift` with the shared layout, add a link to `/about/` in the menu and rebuild. That’s the experience I wanted when I started Swiftlets.

---

## Source code and test environments

**[GitHub · codelynx/swiftlets](https://github.com/codelynx/swiftlets)** · [Tutorial revision `f07f675`](https://github.com/codelynx/swiftlets/tree/f07f6757e332c962914f5a1f4ff8c77b7023f85d)

To follow along, you’ll need Swift 6 or later and Git. [Swiftlets CI passed on both platforms](https://github.com/codelynx/swiftlets/actions/runs/53101075908) at this revision.

- macOS 15.8.3 (arm64) · Swift 6.1.2
- Ubuntu 24.04.5 (x86_64) · Swift 6.4.3
