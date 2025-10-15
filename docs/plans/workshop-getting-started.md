# Swiftlets Workshop Proposal: "Build Your Portfolio with Swift"

**Status**: Proposal
**Target Audience**: Developers new to Swiftlets (iOS/Swift developers preferred)
**Duration**: 60-75 minutes
**Format**: Story-based hands-on workshop
**Delivery**: Marp slide presentation + live coding

---

## Executive Summary

Create a beginner-friendly workshop that introduces Swiftlets through the story of Ben, an iOS developer building his portfolio website. The workshop uses a narrative approach to teach core concepts naturally, then dives into technical architecture in the second half.

**Workshop Philosophy**: "Learn by building something real, then understand how it works"

---

## Part 1: Story-Based Introduction (30-35 minutes)

### The Story: Ben's Portfolio Journey

**Meet Ben**: iOS developer who wants to build a portfolio website but is tired of:
- Learning JavaScript frameworks every 6 months
- Context-switching between Swift and JS
- Missing Swift's type safety in web development
- Fighting with PHP/Node.js deployment

**His Discovery**: Swiftlets lets him use Swift for web development with familiar SwiftUI-style patterns.

### Workshop Flow (Story Mode)

#### Scene 1: "Hello, World!" (5 min)
**Ben's Task**: Create a simple homepage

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

**What Ben learns**:
- File-based routing (`src/index.swift` → `/`)
- SwiftUI-style syntax feels familiar
- No configuration files needed

**Live Demo**:
```bash
./build-site sites/ben-portfolio
./run-site sites/ben-portfolio
# Visit http://localhost:8080/
```

---

#### Scene 2: "Adding an About Page" (5 min)
**Ben's Task**: Create a second page with navigation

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

            // Add navigation
            Nav {
                Link(href: "/", "Home")
                Link(href: "/about", "About")
                Link(href: "/projects", "Projects")
            }
        }
    }
}
```

**What Ben learns**:
- Each Swift file = one route
- File structure defines URLs
- Automatic routing (no configuration!)

**The Magic**: Just create `src/about.swift` and get `/about` automatically

---

#### Scene 3: "Dynamic Content with Query Parameters" (8 min)
**Ben's Task**: Build a project detail page that shows different projects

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
                    description: "iOS weather app with CoreML predictions",
                    tech: ["Swift", "CoreML", "SwiftUI"]
                )
            }
            If(projectId == "taskmanager") {
                ProjectDetail(
                    name: "TaskManager",
                    description: "Productivity app with CloudKit sync",
                    tech: ["Swift", "CloudKit", "Combine"]
                )
            }

            // Highlight section if requested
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

@HTMLBuilder
func ProjectDetail(name: String, description: String, tech: [String]) -> some HTMLElement {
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

**What Ben learns**:
- `@Query` property wrapper extracts URL parameters
- Access via `/project?id=weatherapp`
- Dynamic routing with type-safe parameters
- Conditional rendering with `If` helper

**Live Demo**:
- `/project?id=weatherapp` → Shows WeatherApp
- `/project?id=taskmanager` → Shows TaskManager
- `/project?id=weatherapp&highlight=yes` → Highlighted

---

#### Scene 4: "Contact Form with State" (12 min)
**Ben's Task**: Add a contact form that remembers visitor preferences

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
```

**What Ben learns**:
- `@FormValue` extracts POST data
- `@Cookie` manages state between requests
- `ResponseBuilder` for advanced responses
- Setting cookies via `.cookie()` modifier
- Form handling is type-safe

**Live Demo**:
1. Visit `/contact`
2. Fill out form and submit
3. See personalized thank you page
4. Toggle theme (cookie persists!)

---

### Part 1 Summary Slide

**What Ben Built**:
✅ Homepage (`/`)
✅ About page (`/about`)
✅ Dynamic project pages (`/project?id=...`)
✅ Contact form with cookies (`/contact`)

**What Ben Learned**:
- File-based routing
- SwiftUI-style property wrappers
- Type-safe HTML generation
- Forms and state management

**The Magic**: "It just works, and it feels like SwiftUI"

---

## Part 2: Technical Deep Dive (30-40 minutes)

### "How Does Swiftlets Actually Work?"

Now that Ben has a working site, he wants to understand the internals.

---

#### Topic 1: The Server Architecture (8 min)

**The Request Journey**:
```
Browser Request
    ↓
Swiftlets Server (HTTP listener on port 8080)
    ↓
Route Resolution (find matching .webbin)
    ↓
Spawn Swiftlet Process (run executable)
    ↓
JSON Communication (stdin/stdout)
    ↓
HTML Response
    ↓
Browser Display
```

**Key Insight**: Each route is a **separate executable**, not a function call!

**Example**:
```bash
# Server finds this structure:
sites/ben-portfolio/
├── web/
│   ├── index.webbin      # {"type":"executable","path":"index"}
│   ├── about.webbin      # {"type":"executable","path":"about"}
│   └── contact.webbin    # {"type":"executable","path":"contact"}
└── bin/
    ├── index             # Executable (15MB)
    ├── about             # Executable (15MB)
    └── contact           # Executable (15MB)
```

**Server Logic** (simplified):
```swift
// Pseudo-code of server internals
func handleRequest(path: String) -> Response {
    // 1. Find .webbin file
    let webbin = findWebbin(for: path)  // "/about" → "web/about.webbin"

    // 2. Read webbin config
    let config = parseWebbin(webbin)    // {"type":"executable","path":"about"}

    // 3. Find executable
    let executable = findExecutable(config.path)  // "bin/about"

    // 4. Spawn process
    let process = Process()
    process.executableURL = executable

    // 5. Send request as JSON via stdin
    let request = Request(method: "GET", path: "/about", query: [:], ...)
    process.standardInput = encode(request)

    // 6. Read response from stdout
    let responseBase64 = process.standardOutput.readToEnd()
    let response = decode(responseBase64)

    return response
}
```

**Why This Architecture?**:
- ✅ **Process isolation**: Crashes don't affect other routes
- ✅ **Hot reload**: Replace one executable without server restart
- ✅ **Memory efficient**: Process exits after request
- ✅ **Scalable**: Each route can use different dependencies

---

#### Topic 2: The Build System (10 min)

**What Happens When You Run `./build-site`?**

```bash
./build-site sites/ben-portfolio
```

**Step-by-step**:

1. **Discover Swift files**:
```bash
find sites/ben-portfolio/src -name "*.swift"
# Found:
#   src/index.swift
#   src/about.swift
#   src/contact.swift
```

2. **For each file, compile to executable**:
```bash
# Compile index.swift
swiftc \
    -parse-as-library \
    -module-name Swiftlets \
    Sources/Swiftlets/Core/*.swift \
    Sources/Swiftlets/HTML/**/*.swift \
    sites/ben-portfolio/src/index.swift \
    -o sites/ben-portfolio/bin/index
```

**What's included in compilation**:
- All framework code (`Sources/Swiftlets/`)
- The specific swiftlet (`src/index.swift`)
- Shared components if present (`src/shared/*.swift`)

3. **Generate .webbin markers**:
```bash
# Create web/index.webbin
echo '{"type":"executable","path":"index"}' > web/index.webbin
```

4. **Calculate MD5 checksums** (security):
```bash
md5 sites/ben-portfolio/bin/index > sites/ben-portfolio/bin/index.md5
```

**The Build Output**:
```
sites/ben-portfolio/
├── bin/
│   ├── index           # 15.2 MB
│   ├── index.md5       # Checksum
│   ├── about           # 15.1 MB
│   ├── about.md5
│   ├── contact         # 15.3 MB
│   └── contact.md5
└── web/
    ├── index.webbin
    ├── about.webbin
    └── contact.webbin
```

**Why Each Executable is ~15MB**:
- Includes entire Swift standard library (dynamically linked)
- Includes all Swiftlets framework code
- Includes NIO HTTP server dependencies
- Self-contained but relies on system Swift runtime

**Deployment Trade-off**: Static linking (for environments without Swift runtime) increases size to **100-150MB** per executable because it embeds the entire Swift standard library. Dynamic builds (~15MB) require Swift runtime on the target system.

---

#### Topic 3: The CGI-Like Directory Structure (8 min)

**Swiftlets draws inspiration from classic CGI** but modernized.

**Traditional CGI** (1990s):
```
/cgi-bin/
├── index.pl       # Perl script
├── about.php      # PHP script
└── contact.py     # Python script
```
- Web server executes script for each request
- Script reads environment variables
- Script prints HTTP headers and body to stdout

**Swiftlets Approach** (2024):
```
/sites/my-site/
├── src/           # Source code (NOT web-accessible)
│   ├── index.swift
│   ├── about.swift
│   └── contact.swift
├── bin/           # Compiled executables (NOT web-accessible)
│   ├── index
│   ├── about
│   └── contact
└── web/           # Web root (PUBLIC)
    ├── index.webbin      # Route marker
    ├── about.webbin
    ├── contact.webbin
    ├── styles/
    │   └── main.css
    └── images/
        └── logo.png
```

**Key Differences from CGI**:
1. **Type Safety**: Swift vs scripting languages
2. **Compilation**: Pre-compiled vs interpreted
3. **Security**: Source code never in web root
4. **Performance**: Compiled binaries vs scripts
5. **Modern Protocol**: JSON over stdin/stdout vs environment variables

**The .webbin File**:
```json
{
  "type": "executable",
  "path": "index"
}
```

**Purpose**:
- Tells server "this route uses an executable"
- Maps URL path to executable location
- Extensible (future: could support `"type": "static"`, `"type": "proxy"`, etc.)

**Security Model**:
```
WEB ROOT (public)          NOT PUBLIC
└── web/                   ├── src/     (source code)
    ├── *.webbin           └── bin/     (executables)
    ├── *.css
    └── *.jpg
```
Only files in `web/` are accessible. Executables run by server, never downloaded.

---

#### Topic 4: Route Resolution (How Server Finds Executables) (8 min)

**Request**: `GET /project?id=weatherapp`

**Server's Resolution Process**:

1. **Parse URL**:
```swift
let url = "/project?id=weatherapp"
let path = "/project"
let query = ["id": "weatherapp"]
```

2. **Look for .webbin**:
```swift
// Try exact match first
if exists("web/project.webbin") {
    // Found it!
    return loadWebbin("web/project.webbin")
}

// Try index file in directory
if exists("web/project/index.webbin") {
    return loadWebbin("web/project/index.webbin")
}

// 404 - Not found
return notFound()
```

3. **Read .webbin config**:
```swift
let webbin = parseJSON("web/project.webbin")
// {"type": "executable", "path": "project"}
```

4. **Find executable**:
```swift
let platform = detectPlatform()  // "macos/arm64"
let execPath = "bin/\(platform)/project"
// Result: "bin/macos/arm64/project"
```

5. **Verify integrity** (optional):
```swift
let checksum = md5(execPath)
let expected = readFile("\(execPath).md5")
assert(checksum == expected)
```

6. **Execute**:
```swift
let process = Process()
process.executableURL = URL(fileURLWithPath: execPath)
process.standardInput = encode(request)
let output = process.standardOutput.readToEnd()
return decode(output)
```

**Special Routes**:
- `/` → `web/index.webbin` → `bin/index`
- `/about/` → `web/about/index.webbin` → `bin/about/index`
- `/api/users.json` → `web/api/users.json.webbin` → `bin/api/users.json`

**Fallback to Static Files**:
```swift
// If no .webbin found, try static file
if exists("web/\(path)") {
    return serveStaticFile("web/\(path)")
}
```

**Example**:
- `/styles/main.css` → No .webbin → Serve `web/styles/main.css`
- `/images/logo.png` → No .webbin → Serve `web/images/logo.png`

---

#### Topic 5: Sharing Data Between Swiftlets (6 min)

**The Challenge**: Each swiftlet is a separate process. How do they share data?

**Approach 1: Cookies** (Client-Side State)
```swift
// Set cookie in one route
@main
struct LoginPage: SwiftletMain {
    var body: ResponseBuilder {
        ResponseWith {
            H1("Logged in!")
        }
        .cookie("session", value: "abc123", httpOnly: true)
    }
}

// Read cookie in another route
@main
struct ProfilePage: SwiftletMain {
    @Cookie("session") var sessionId: String?

    var body: some HTMLElement {
        if let session = sessionId {
            H1("Welcome back! Session: \(session)")
        } else {
            H1("Please log in")
        }
    }
}
```

**Approach 2: Shared Storage** (File System)
```swift
// Route 1: Save data
@main
struct SaveData: SwiftletMain {
    @FormValue("username") var username: String?

    var body: some HTMLElement {
        if let user = username {
            // Save to shared storage
            let data = user.data(using: .utf8)!
            let path = "sites/my-site/var/last-user.txt"
            try? data.write(to: URL(fileURLWithPath: path))
            return P("Saved: \(user)")
        }
        return P("No data")
    }
}

// Route 2: Read data
@main
struct ReadData: SwiftletMain {
    var body: some HTMLElement {
        let path = "sites/my-site/var/last-user.txt"
        if let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let user = String(data: data, encoding: .utf8) {
            return P("Last user was: \(user)")
        }
        return P("No data found")
    }
}
```

**Approach 3: External Database** (Recommended for Production)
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
            return ResponseWith {
                Pre(encodeJSON(user))
            }
            .contentType("application/json")
        }

        return ResponseWith {
            Pre("No user ID provided")
        }
        .status(400)
    }
}
```

**Storage Structure**:
```
sites/my-site/
├── src/          # Source code
├── bin/          # Executables
├── web/          # Public files
├── var/          # Variable data (sessions, temp files)
│   ├── sessions/
│   ├── uploads/
│   └── cache/
└── res/          # Resources (configs, templates)
    └── config.json
```

**Future Enhancement**: SwiftletContext API (in development)
```swift
// Planned API (not yet implemented)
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

---

### Part 2 Summary Slide

**Technical Concepts Covered**:
✅ Server architecture (process-per-route model)
✅ Build system (swiftc compilation + .webbin generation)
✅ CGI-like directory structure (separation of concerns)
✅ Route resolution (URL → .webbin → executable)
✅ Data sharing (cookies, filesystem, databases)

**Ben's Understanding**:
- "Now I know **how** it works, not just **that** it works"
- "The architecture makes sense for hot reload and isolation"
- "It's like CGI but modern, fast, and type-safe"

---

## Workshop Delivery

### Format

**Slides**: Marp presentation (dark theme for developer audience)

**Live Coding**: VS Code with terminal split-screen
- Left: Code editor
- Right: Terminal with server logs

**Pace**:
- Part 1: Casual, story-driven, focus on "what"
- Part 2: Technical, diagram-heavy, focus on "how"

### Materials Needed

1. **Slide Deck**: `docs/workshops/getting-started/slides.md` (Marp)
2. **Example Code**: `sites/ben-portfolio/` (starter + completed)
3. **Diagrams**: Server architecture, build process, route resolution
4. **Handout**: Quick reference card with commands and API

### Prerequisites

**Participants should have**:
- macOS or Linux
- Swift 6.0+ installed
- Basic Swift knowledge
- Terminal familiarity

**Workshop provides**:
- Pre-cloned Swiftlets repo
- Pre-built server binary
- Starter project template

---

## Success Metrics

**Participants will be able to**:
- [ ] Create a multi-page website with Swiftlets
- [ ] Use property wrappers (`@Query`, `@Cookie`, `@FormValue`)
- [ ] Handle forms and dynamic content
- [ ] Explain the server architecture
- [ ] Understand the build process
- [ ] Debug routing issues

**Feedback Collection**:
- Post-workshop survey
- Code challenges (optional homework)
- Discord/Slack Q&A session

---

## Next Steps

1. **Create Marp slides** (`docs/workshops/getting-started/slides.md`)
2. **Build example project** (`sites/ben-portfolio/`)
3. **Record video walkthrough** (YouTube)
4. **Write detailed instructor notes**
5. **Test with pilot group** (get feedback)
6. **Publish workshop materials** (GitHub)

---

## Appendix: Alternative Story Ideas

**If targeting different audiences**:

### Story 2: "Sarah's Blog Platform"
- **Audience**: Content creators, bloggers
- **Focus**: Markdown to HTML, RSS feeds, static generation
- **Technical**: File-based CMS, template rendering

### Story 3: "Carlos's API Gateway"
- **Audience**: Backend developers
- **Focus**: JSON APIs, authentication, rate limiting
- **Technical**: Middleware, database integration, caching

### Story 4: "Emma's E-commerce Store"
- **Audience**: Full-stack developers
- **Focus**: Shopping cart, payments, sessions
- **Technical**: State management, external APIs, security

---

## Conclusion

This workshop proposal provides a **dual-layer learning experience**:

1. **Beginner layer**: Story-based, practical, builds confidence
2. **Advanced layer**: Technical depth, satisfies curiosity, enables mastery

By following Ben's journey, participants see **why** Swiftlets exists (the pain points it solves) before learning **how** it works (the architecture).

**Key Innovation**: Most workshops teach "how" first. This teaches "what you can do" first, then "how it does it."

---

**Status**: Ready for review and refinement
**Next Action**: Get feedback on proposal, then proceed to slide creation
