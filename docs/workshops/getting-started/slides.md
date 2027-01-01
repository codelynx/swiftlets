---
marp: true
theme: default
class: invert
paginate: true
backgroundColor: #1a1a1a
color: #e0e0e0
header: 'Swiftlets Workshop'
footer: 'Build Your Portfolio with Swift | swiftlets.dev'
---

<!-- _class: lead -->
<!-- _paginate: false -->

# **Swiftlets**
## Build Your Portfolio with Swift

*Web development with SwiftUI-style patterns*

---

<!-- _header: '' -->

## Workshop Mission

**Learn how to build dynamic websites using Swift**, so iOS developers can leverage their existing skills for web development.

**Format**: Story-driven introduction + technical deep dive

---

## Meet Ben

You're **Ben**, an iOS developer who wants to build a portfolio website.

**Ben's frustrations**:
- Learning new JavaScript frameworks every 6 months
- Context-switching between Swift and JS
- Missing Swift's type safety on the web
- Fighting with PHP/Node.js deployment

**Today**: Build your portfolio with Swift using Swiftlets

---

## What We'll Build

**Part 1** (30 min): Story mode
- Homepage with SwiftUI-style syntax
- About page with navigation
- Dynamic project pages with query parameters
- Contact form with cookies and state

**Part 2** (30 min): How it works
- Server architecture (process-per-route)
- Build system internals
- CGI-like directory structure
- Route resolution
- Data sharing between swiftlets

---

<!-- _class: lead -->

# Part 1
## Ben's Portfolio Journey

---

## Scene 1: Hello, World! 👋

**Ben's Task**: Create a simple homepage

**Time**: 5 minutes

---

### The Code

```swift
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
```

---

### What Ben Learns

✅ **File-based routing**: `src/index.swift` → `/`
✅ **SwiftUI-style syntax**: Feels familiar!
✅ **No configuration**: Just write Swift code

---

### Live Demo

```bash
# Build the site
./build-site sites/ben-portfolio

# Run the server
./run-site sites/ben-portfolio

# Visit http://localhost:8080/
```

**It just works!** 🎉

---

## Scene 2: Adding an About Page

**Ben's Task**: Create a second page with navigation

**Time**: 5 minutes

---

### The Code

```swift
// src/about.swift
import Swiftlets

@main
struct AboutPage: SwiftletMain {
    var title = "About Ben"

    var body: some HTMLElement {
        VStack(spacing: 30) {
            H1("About Me")
            P("I've been building iOS apps for 5 years...")

            Nav {
                Link(href: "/", "Home")
                Link(href: "/about", "About")
                Link(href: "/projects", "Projects")
            }
        }
    }
}
```

---

### What Ben Learns

✅ **Each file = one route**: `src/about.swift` → `/about`
✅ **File structure defines URLs**: No routing config!
✅ **Automatic routing**: Just create the file

**The Magic**: Create `src/about.swift`, get `/about` automatically

---

## Scene 3: Dynamic Project Pages

**Ben's Task**: Build a project detail page with query parameters

**Time**: 8 minutes

---

### The Code (Part 1)

```swift
// src/project.swift
import Swiftlets

@main
struct ProjectPage: SwiftletMain {
    @Query("id") var projectId: String?
    @Query("highlight") var shouldHighlight: String?

    var title: String {
        "Project: \(projectId ?? "Unknown")"
    }

    var body: some HTMLElement {
        Container {
            If(projectId == "weatherapp") {
                ProjectDetail(
                    name: "WeatherApp",
                    description: "iOS weather app with CoreML",
                    tech: ["Swift", "CoreML", "SwiftUI"]
                )
            }
```

---

### The Code (Part 2)

```swift
            If(projectId == "taskmanager") {
                ProjectDetail(
                    name: "TaskManager",
                    description: "Productivity app with CloudKit",
                    tech: ["Swift", "CloudKit", "Combine"]
                )
            }

            If(shouldHighlight == "yes") {
                Div {
                    P("⭐ Featured Project!")
                        .style("background", "#fff3cd")
                        .style("padding", "10px")
                }
            }
        }
    }
}
```

---

### Helper Function

```swift
@HTMLBuilder
func ProjectDetail(name: String, description: String, tech: [String])
    -> some HTMLElement
{
    VStack(spacing: 20) {
        H2(name)
        P(description)
        UL {
            ForEach(tech) { technology in
                LI(technology)
            }
        }
    }
}
```

---

### What Ben Learns

✅ **`@Query` property wrapper**: Extracts URL parameters
✅ **Type-safe routing**: `/project?id=weatherapp`
✅ **Conditional rendering**: `If` helper
✅ **Composable functions**: `@HTMLBuilder`

---

### Live Demo

Test different URLs:

- `/project?id=weatherapp` → Shows WeatherApp
- `/project?id=taskmanager` → Shows TaskManager
- `/project?id=weatherapp&highlight=yes` → Highlighted!

**Dynamic content with type safety** ✨

---

## Scene 4: Contact Form with State

**Ben's Task**: Add a contact form that remembers theme preference

**Time**: 12 minutes

---

### The Code (Part 1)

```swift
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
```

---

### The Code (Part 2)

```swift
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
                    Link(href: "/contact", "Send another")
                }
            }
        }
```

---

### The Code (Part 3)

```swift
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
```

---

### The Code (Part 4)

```swift
                // Contact form
                Form(action: "/contact", method: "POST") {
                    Input(type: "text", name: "name",
                          placeholder: "Your name")
                        .attribute("required", "true")
                    Input(type: "email", name: "email",
                          placeholder: "Your email")
                        .attribute("required", "true")
                    TextArea(name: "message",
                             placeholder: "Your message")
                        .attribute("required", "true")
                        .attribute("rows", "5")
                    Button("Send Message", type: "submit")
                        .class("btn btn-primary")
                }
            }
        }
```

---

### The Code (Part 5 - Final)

```swift
        .cookie("theme", value: currentTheme)
        .contentType("text/html; charset=utf-8")
    }
}
```

---

### What Ben Learns

✅ **`@FormValue`**: Extracts POST data
✅ **`@Cookie`**: Manages state between requests
✅ **`@Query`**: Handles theme toggle links
✅ **`ResponseBuilder`**: Advanced responses
✅ **Type-safe forms**: No string parsing!

---

### Live Demo

1. Visit `/contact`
2. Fill out form and submit → Personalized thank you page
3. Click theme toggle → Cookie persists!
4. Refresh page → Theme remembered!

**Stateful web apps with Swift** 🎯

---

## Part 1 Summary

**What Ben Built**:
✅ Homepage (`/`)
✅ About page (`/about`)
✅ Dynamic project pages (`/project?id=...`)
✅ Contact form with cookies (`/contact`)

**What Ben Learned**:
- File-based routing
- SwiftUI-style property wrappers (`@Query`, `@Cookie`, `@FormValue`)
- Type-safe HTML generation
- Forms and state management

---

<!-- _class: lead -->

# Part 2
## How Does It Work?

*Technical Deep Dive*

---

## Ben's Question

> "This is great, but **how** does it actually work under the hood?"

Let's explore:
1. Server architecture
2. Build system
3. Directory structure
4. Route resolution
5. Data sharing

---

## Topic 1: Server Architecture

**Key Insight**: Each route is a **separate executable**, not a function!

**Time**: 8 minutes

---

### The Request Journey

```
Browser Request
    ↓
Swiftlets Server (port 8080)
    ↓
Route Resolution (find .webbin)
    ↓
Spawn Swiftlet Process
    ↓
JSON via stdin/stdout
    ↓
HTML Response
    ↓
Browser Display
```

---

### Example: What the Server Sees

```bash
sites/ben-portfolio/
├── web/
│   ├── index.webbin      # {"type":"executable","path":"index"}
│   ├── about.webbin
│   └── contact.webbin
└── bin/
    ├── index             # Executable (15MB)
    ├── about             # Executable (15MB)
    └── contact           # Executable (15MB)
```

**Each route = separate process**

---

### Server Logic (Pseudo-code)

```swift
func handleRequest(path: String) -> Response {
    // 1. Find .webbin file
    let webbin = findWebbin(for: path)
    // "/about" → "web/about.webbin"

    // 2. Read config
    let config = parseJSON(webbin)
    // {"type": "executable", "path": "about"}

    // 3. Find executable
    let executable = "bin/\(config.path)"
```

---

### Server Logic (continued)

```swift
    // 4. Spawn process
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executable)

    // 5. Send request as JSON via stdin
    let request = Request(method: "GET", path: "/about", ...)
    process.standardInput = encode(request)

    // 6. Read response from stdout
    let output = process.standardOutput.readToEnd()
    return decode(output)
}
```

---

### Why This Architecture?

✅ **Process isolation**: Crash in one route doesn't affect others
✅ **Hot reload**: Replace executable without server restart
✅ **Memory efficient**: Process exits after request
✅ **Scalable**: Each route can use different dependencies

**Trade-off**: Slight startup overhead per request

---

## Topic 2: The Build System

**What happens when you run `./build-site`?**

**Time**: 10 minutes

---

### Build Process: Step 1

**Discover Swift files**:

```bash
find sites/ben-portfolio/src -name "*.swift"

# Found:
#   src/index.swift
#   src/about.swift
#   src/contact.swift
```

---

### Build Process: Step 2

**Compile each file to executable**:

```bash
swiftc \
    -parse-as-library \
    -module-name Swiftlets \
    Sources/Swiftlets/Core/*.swift \
    Sources/Swiftlets/HTML/**/*.swift \
    sites/ben-portfolio/src/index.swift \
    -o sites/ben-portfolio/bin/index
```

**What's included**:
- All Swiftlets framework code
- The specific swiftlet
- Shared components (if present)

---

### Build Process: Step 3

**Generate .webbin markers**:

```bash
echo '{"type":"executable","path":"index"}' \
  > web/index.webbin
```

**Purpose**: Tells server this route uses an executable

---

### Build Process: Step 4

**Calculate MD5 checksums** (security):

```bash
md5 sites/ben-portfolio/bin/index \
  > sites/ben-portfolio/bin/index.md5
```

**Purpose**: Integrity verification (optional)

---

### Build Output

```
sites/ben-portfolio/
├── bin/
│   ├── index           # 15.2 MB
│   ├── index.md5
│   ├── about           # 15.1 MB
│   ├── about.md5
│   ├── contact         # 15.3 MB
│   └── contact.md5
└── web/
    ├── index.webbin
    ├── about.webbin
    └── contact.webbin
```

---

### Why ~15MB per Executable?

- Swift standard library (dynamically linked)
- All Swiftlets framework code
- NIO HTTP dependencies
- Self-contained but needs Swift runtime

**Deployment trade-off**:
- **Dynamic** (~15MB): Requires Swift runtime on server
- **Static** (100-150MB): Embeds entire Swift stdlib, no runtime needed

---

## Topic 3: Directory Structure

**Swiftlets = Modern CGI**

**Time**: 8 minutes

---

### Traditional CGI (1990s)

```
/cgi-bin/
├── index.pl       # Perl script
├── about.php      # PHP script
└── contact.py     # Python script
```

- Web server executes script per request
- Reads environment variables
- Prints to stdout

---

### Swiftlets Approach (2024)

```
sites/my-site/
├── src/           # Source (NOT web-accessible)
│   ├── index.swift
│   ├── about.swift
│   └── contact.swift
├── bin/           # Executables (NOT web-accessible)
│   ├── index
│   ├── about
│   └── contact
└── web/           # Web root (PUBLIC)
    ├── index.webbin
    ├── styles/main.css
    └── images/logo.png
```

---

### Key Differences from CGI

1. **Type Safety**: Swift vs scripting languages
2. **Compilation**: Pre-compiled vs interpreted
3. **Security**: Source never in web root
4. **Performance**: Compiled binaries
5. **Modern Protocol**: JSON over stdin/stdout

**Same spirit, modern execution**

---

### The .webbin File

```json
{
  "type": "executable",
  "path": "index"
}
```

**Purpose**:
- Route marker (tells server "executable here")
- Maps URL → executable location
- Extensible (future: `"type": "static"`, `"type": "proxy"`)

---

### Security Model

```
WEB ROOT (public)          NOT PUBLIC
└── web/                   ├── src/     (source)
    ├── *.webbin           └── bin/     (executables)
    ├── *.css
    └── *.jpg
```

✅ Only `web/` is accessible
✅ Executables run by server, never downloaded
✅ Source code never exposed

---

## Topic 4: Route Resolution

**How does the server find executables?**

**Time**: 8 minutes

---

### Example Request

```
GET /project?id=weatherapp
```

**Server's job**: Find the right executable to handle this request

---

### Resolution Process: Step 1

**Parse URL**:

```swift
let url = "/project?id=weatherapp"
let path = "/project"
let query = ["id": "weatherapp"]
```

---

### Resolution Process: Step 2

**Look for .webbin**:

```swift
// Try exact match first
if exists("web/project.webbin") {
    return loadWebbin("web/project.webbin")  // Found!
}

// Try index in directory
if exists("web/project/index.webbin") {
    return loadWebbin("web/project/index.webbin")
}

// Not found
return notFound()  // 404
```

---

### Resolution Process: Step 3

**Read .webbin config**:

```swift
let webbin = parseJSON("web/project.webbin")
// {"type": "executable", "path": "project"}
```

---

### Resolution Process: Step 4

**Find executable**:

```swift
let platform = detectPlatform()  // "macos/arm64"
let execPath = "bin/\(platform)/project"
// Result: "bin/macos/arm64/project"
```

**Platform-specific**: Different binaries for macOS/Linux, Intel/ARM

---

### Resolution Process: Step 5

**Verify integrity** (optional):

```swift
let checksum = md5(execPath)
let expected = readFile("\(execPath).md5")
assert(checksum == expected)
```

---

### Resolution Process: Step 6

**Execute**:

```swift
let process = Process()
process.executableURL = URL(fileURLWithPath: execPath)
process.standardInput = encode(request)
let output = process.standardOutput.readToEnd()
return decode(output)
```

---

### Special Routes

- `/` → `web/index.webbin` → `bin/index`
- `/about/` → `web/about/index.webbin` → `bin/about/index`
- `/api/users.json` → `web/api/users.json.webbin` → `bin/api/users.json`

**Flexible naming for different use cases**

---

### Fallback: Static Files

```swift
// If no .webbin found, try static file
if exists("web/\(path)") {
    return serveStaticFile("web/\(path)")
}
```

**Examples**:
- `/styles/main.css` → Serve `web/styles/main.css`
- `/images/logo.png` → Serve `web/images/logo.png`

---

## Topic 5: Sharing Data

**The Challenge**: Each swiftlet is a separate process. How do they share data?

**Time**: 6 minutes

---

### Approach 1: Cookies (Client-Side)

```swift
// Route 1: Set cookie
@main
struct LoginPage: SwiftletMain {
    var body: ResponseBuilder {
        ResponseWith { H1("Logged in!") }
            .cookie("session", value: "abc123", httpOnly: true)
    }
}

// Route 2: Read cookie
@main
struct ProfilePage: SwiftletMain {
    @Cookie("session") var sessionId: String?

    var body: some HTMLElement {
        H1("Session: \(sessionId ?? "none")")
    }
}
```

---

### Approach 2: Shared Storage (File System)

```swift
// Route 1: Save data
@main
struct SaveData: SwiftletMain {
    @FormValue("username") var username: String?

    var body: some HTMLElement {
        if let user = username {
            let data = user.data(using: .utf8)!
            let path = "sites/my-site/var/last-user.txt"
            try? data.write(to: URL(fileURLWithPath: path))
            return P("Saved: \(user)")
        }
        return P("No data")
    }
}
```

---

### Approach 2 (continued)

```swift
// Route 2: Read data
@main
struct ReadData: SwiftletMain {
    var body: some HTMLElement {
        let path = "sites/my-site/var/last-user.txt"
        if let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let user = String(data: data, encoding: .utf8) {
            return P("Last user: \(user)")
        }
        return P("No data found")
    }
}
```

---

### Approach 3: External Database

```swift
// Pseudo-code with SQLite
import SQLite3

@main
struct UserAPI: SwiftletMain {
    @Query("id") var userId: String?

    var body: ResponseBuilder {
        let db = openDatabase("sites/my-site/var/users.db")
        if let id = userId {
            let user = queryUser(db, id: id)
            return ResponseWith { Pre(encodeJSON(user)) }
                .contentType("application/json")
        }
        return ResponseWith { Pre("No ID") }.status(400)
    }
}
```

---

### Storage Structure

```
sites/my-site/
├── src/          # Source code
├── bin/          # Executables
├── web/          # Public files
├── var/          # Variable data
│   ├── sessions/
│   ├── uploads/
│   └── cache/
└── res/          # Resources
    └── config.json
```

**Convention**: Use `var/` for mutable data, `res/` for configs

---

### Future: SwiftletContext API

```swift
// Planned (not yet implemented)
@main
struct FuturePage: SwiftletMain {
    @Environment(\.context) var context: SwiftletContext

    var body: some HTMLElement {
        let config = context.resource("config.json")
        context.storage.write("key", value: "data")
        // ...
    }
}
```

**Coming soon**: Unified API for resources and storage

---

## Part 2 Summary

**Technical Concepts Covered**:
✅ Server architecture (process-per-route)
✅ Build system (swiftc + .webbin)
✅ CGI-like structure (modern & secure)
✅ Route resolution (URL → executable)
✅ Data sharing (cookies, files, databases)

---

## Ben's Understanding

> "Now I know **how** it works, not just **that** it works!"

- Architecture makes sense for hot reload and isolation
- It's like CGI but modern, fast, and type-safe
- Process model trades startup time for reliability

**Ben is ready to build real web apps with Swift** 🚀

---

<!-- _class: lead -->

# Workshop Complete!

## What You've Learned

---

## Skills Acquired

**Part 1**: Practical
- File-based routing
- SwiftUI-style property wrappers
- Type-safe HTML generation
- Forms and state management

**Part 2**: Deep knowledge
- Server internals
- Build process
- Architecture decisions
- Data sharing patterns

---

## Next Steps

1. **Explore**: Check out `/showcase` for more components
2. **Study**: Read the source at `sites/swiftlets-site/`
3. **Build**: Create your own site
4. **Share**: Deploy to production!

---

## Resources

**Documentation**: [github.com/codelynx/swiftlets](https://github.com/codelynx/swiftlets)
**Examples**: `sites/swiftlets-site/` (this site!)
**Community**: GitHub Discussions

**License**: MIT

---

<!-- _class: lead -->
<!-- _paginate: false -->

# **Thank You!**

## Questions?

*Ready to build web apps with Swift?*

**Start building**: `./build-site sites/my-site`
**Join us**: github.com/codelynx/swiftlets

---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: '' -->

# Bonus: Quick Reference

*Command cheat sheet*

---

## Essential Commands

```bash
# Build your site
./build-site sites/my-site

# Run the server
./run-site sites/my-site

# Build and run combined
./run-site sites/my-site --build

# Force rebuild all
./build-site sites/my-site --force

# Custom port
./run-site sites/my-site --port 3000
```

---

## Property Wrappers

```swift
@Query("name") var name: String?              // URL params
@FormValue("email") var email: String?        // POST data
@Cookie("session") var session: String?       // Cookies
@JSONBody<User>() var user: User?             // JSON body
@Environment(\.request) var request: Request  // Full request
```

---

## Common Patterns

```swift
// Conditional rendering
If(condition) {
    Content()
}

// Lists
ForEach(items) { item in
    LI(item.name)
}

// Layout
VStack(spacing: 20) { /* ... */ }
HStack { /* ... */ }
Container(maxWidth: .large) { /* ... */ }
```

---

## Response Modifiers

```swift
ResponseWith {
    H1("Hello")
}
.contentType("text/html; charset=utf-8")
.cookie("name", value: "value")
.header("X-Custom", value: "value")
.status(200)
```

---

<!-- _class: lead -->
<!-- _paginate: false -->

# End of Workshop

*Happy coding with Swiftlets! 🎉*

**swiftlets.dev**
