# The Swiftlet Executable Model

**Status**: Implemented
**Created**: 2024-06-01
**Updated**: 2025-10-15

---

## Overview

Swiftlets is built on a simple but powerful idea: **each route is an independent executable process**. This "process-per-route" model, inspired by classic CGI but modernized with Swift, provides isolation, hot-reload capabilities, and architectural simplicity.

---

## The Core Concept

### Traditional Web Frameworks
```
One Long-Running Server Process
└── Handles All Routes
    ├── Route 1 (function)
    ├── Route 2 (function)
    ├── Route 3 (function)
    └── Route N (function)
```

**Problem**: All routes share memory. One crash affects everything.

---

### Swiftlets Approach
```
Web Server (Router only)
├── /index → Spawn bin/index → Response → Terminate
├── /about → Spawn bin/about → Response → Terminate
└── /contact → Spawn bin/contact → Response → Terminate
```

**Benefit**: Complete isolation. Crashes affect only that request.

---

## Request Flow

Let's trace a request through the system:

### 1. Browser Request
```
GET /project?id=weatherapp HTTP/1.1
Host: localhost:8080
Cookie: theme=dark
```

### 2. Server Receives Request
```swift
// Swiftlets Server (SwiftNIO HTTP handler)
func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    let request = unwrapInboundIn(data)

    // Extract path
    let path = request.uri // "/project"

    // Find executable
    let executable = resolveExecutable(for: path)
    // Result: "sites/my-site/bin/project"
}
```

### 3. Server Spawns Process
```swift
let process = Process()
process.executableURL = URL(fileURLWithPath: executable)

// Send request as JSON via stdin
let requestJSON = encodeRequest(request)
process.standardInput = Pipe()
process.standardInput.write(requestJSON)

// Capture output
process.standardOutput = Pipe()
```

### 4. Swiftlet Receives Request
```swift
// Inside bin/project executable
@main
struct ProjectPage: SwiftletMain {
    @Query("id") var projectId: String?  // "weatherapp"
    @Cookie("theme") var theme: String?  // "dark"

    var body: some HTMLElement {
        H1("Project: \(projectId ?? "Unknown")")
    }
}

// Framework handles:
// 1. Read JSON from stdin
// 2. Parse request
// 3. Extract query params and cookies
// 4. Call body property
// 5. Render HTML
// 6. Encode response as JSON
// 7. Write to stdout
```

### 5. Server Reads Response
```swift
// Response from stdout (base64-encoded JSON)
let output = process.standardOutput.readToEnd()
let response = decodeResponse(output)

// Send to browser
context.write(response)
```

### 6. Process Terminates
```swift
process.waitUntilExit()
// Process is gone, memory is freed
```

---

## Communication Protocol

### Request Format (stdin → swiftlet)
```json
{
  "method": "GET",
  "path": "/project",
  "query": {
    "id": "weatherapp",
    "highlight": "yes"
  },
  "headers": {
    "Host": "localhost:8080",
    "Cookie": "theme=dark"
  },
  "cookies": {
    "theme": "dark"
  },
  "body": null,
  "formData": null
}
```

### Response Format (swiftlet → stdout)
```
Base64-encoded JSON:
{
  "status": 200,
  "headers": {
    "Content-Type": "text/html; charset=utf-8",
    "Set-Cookie": "theme=dark; Path=/; HttpOnly"
  },
  "body": "<!DOCTYPE html><html>..."
}
```

**Why base64?** Ensures binary safety and clean separation between response data and any debug output.

---

## Why This Architecture?

### 1. Complete Isolation

**Problem Solved**: Route crashes don't affect others

**Example**:
```swift
// This crash only affects /crash route
@main
struct CrashPage: SwiftletMain {
    var body: some HTMLElement {
        fatalError("Oops!")  // Process terminates
    }
}
// Server continues serving other routes normally
```

**Traditional frameworks**: Crash affects entire server.

---

### 2. Hot Reload Without Restart

**Problem Solved**: See code changes immediately

**How it works**:
```bash
# 1. Edit source
vim src/index.swift

# 2. Rebuild (just this file)
./build-site sites/my-site  # ~5 seconds

# 3. Next request uses new executable
# No server restart needed!
```

**Traditional frameworks**: Restart entire server, lose connections.

---

### 3. Simple Mental Model

**Problem Solved**: Easy to understand and debug

**File = Route = Executable**:
```
src/index.swift    → bin/index    → GET /
src/about.swift    → bin/about    → GET /about
src/contact.swift  → bin/contact  → GET /contact
```

**Debugging**: Just run the executable directly!
```bash
# Simulate a request
echo '{"method":"GET","path":"/about","query":{}}' | bin/about
```

---

### 4. Memory Efficiency

**Problem Solved**: No long-running process accumulating memory

**Memory lifecycle**:
```
Request arrives → Spawn (15MB) → Process → Response → Terminate (0MB)
```

**Each request**:
- Starts fresh (no memory leaks carry over)
- Frees memory immediately after response
- No garbage collection needed

**Traditional frameworks**: Memory accumulates, requires restarts.

---

### 5. Language Agnostic (Future)

**Problem Solved**: Mix languages in one site

**Future possibility**:
```
src/index.swift        → Swift swiftlet
src/api/users.py       → Python swiftlet (future)
src/analytics.go       → Go swiftlet (future)
```

Protocol is language-independent (JSON in/out).

---

## Trade-offs

### Advantages ✅

| Benefit | Impact |
|---------|--------|
| **Isolation** | Crashes can't cascade |
| **Hot reload** | Fast development iteration |
| **Simplicity** | Easy to understand and debug |
| **Memory** | No accumulation between requests |
| **Deployment** | Update one route at a time |

### Disadvantages ❌

| Cost | Impact | Mitigation |
|------|--------|------------|
| **Startup overhead** | ~5-10ms per request | Acceptable for most use cases |
| **No shared state** | Can't share memory | Use cookies, files, or databases |
| **Disk space** | Each executable ~15MB | Build dynamic (smaller) |
| **Build time** | Must compile each file | Incremental builds, parallel compilation |

---

## Performance Characteristics

### Startup Time
```
Process spawn:     ~5ms
JSON parse:        ~1ms
Execute:          varies
JSON encode:       ~1ms
Total overhead:    ~7ms + execution time
```

**Acceptable for**:
- Web pages (humans don't notice 7ms)
- Low-traffic APIs
- Development/prototyping

**Not ideal for**:
- High-frequency APIs (>1000 req/s per route)
- Microsecond-latency requirements

**Future mitigation**: Process pooling (planned)

---

### Memory Usage
```
Per-request memory:
  Executable load:     15MB (dynamic) or 100-150MB (static)
  Runtime allocation:  varies (depends on your code)
  Total:              15MB + your allocations

After response: All freed (process terminates)
```

**Benefit**: Predictable, no memory leaks.

---

## Comparison with CGI

### Similarities

|  | CGI | Swiftlets |
|--|-----|-----------|
| **Model** | Process per request | Process per request |
| **Protocol** | Environment vars + stdin/stdout | JSON stdin/stdout |
| **Isolation** | Complete | Complete |
| **Language** | Any | Swift (extensible) |

### Improvements

| Aspect | CGI | Swiftlets |
|--------|-----|-----------|
| **Type Safety** | None (strings) | Full (Swift types) |
| **Performance** | Interpreted scripts | Compiled executables |
| **Protocol** | Text parsing | Structured JSON |
| **Modern APIs** | Basic | SwiftUI-style |
| **Security** | Scripts in web root | Source separated |

---

## Implementation Details

### Executable Structure

Each swiftlet executable contains:
```
Executable Binary (~15MB dynamic, ~150MB static)
├── Swift Standard Library
├── NIO Networking Stack
├── Swiftlets Framework
│   ├── Core (Request/Response)
│   ├── HTML DSL
│   ├── Property Wrappers (@Query, @Cookie, etc.)
│   └── Builders
└── Your Code (the swiftlet)
```

**Why so large?**
- Dynamic builds (~15MB): Link Swift stdlib dynamically (requires Swift runtime on server)
- Static builds (~150MB): Embed entire Swift stdlib (no runtime needed)

---

### Process Management

Current implementation:
```swift
// Simplified server logic
func handleRequest(path: String) -> Response {
    // 1. Find executable
    guard let executable = findExecutable(for: path) else {
        return notFoundResponse()
    }

    // 2. Spawn process
    let process = Process()
    process.executableURL = executable

    // 3. Send request
    let request = encodeRequest(...)
    process.standardInput.write(request)

    // 4. Receive response
    let output = process.standardOutput.readToEnd()
    let response = decodeResponse(output)

    // 5. Process terminates automatically
    process.waitUntilExit()

    return response
}
```

**Future enhancement**: Process pooling (keep processes alive, reuse them)

---

## Security Model

### Separation of Concerns
```
NOT accessible from web:
├── src/           # Source code
└── bin/           # Executables

Accessible from web:
└── web/           # Static files + .webbin markers
    ├── styles/
    ├── images/
    └── *.webbin   # Route markers (metadata only)
```

**Benefit**: Source code and executables are never directly exposed.

---

### Process Isolation

Each swiftlet runs as a separate process:
- Cannot access other swiftlets' memory
- Cannot crash other swiftlets
- Limited to its own execution context

**Future enhancement**: OS-level sandboxing (seccomp, containers)

---

## Alternatives Considered

### Alternative 1: Shared Library (.dylib/.so)

**Approach**: Load each route as a dynamic library instead of spawning processes.

**Pros**:
- Faster (no process spawn)
- Less memory (shared address space)

**Cons**:
- No isolation (crashes affect server)
- No hot reload (can't unload .dylib cleanly on macOS)
- Complexity (symbol conflicts, versioning)

**Decision**: Rejected. Isolation and hot reload are core features.

---

### Alternative 2: Scripting Language (PHP-style)

**Approach**: Interpret source files on each request.

**Pros**:
- No compilation step
- Instant updates

**Cons**:
- No type safety
- Slower execution
- Runtime errors

**Decision**: Rejected. Type safety is a core value.

---

### Alternative 3: Single Server with Router (Rails/Django-style)

**Approach**: All routes in one process, router dispatches to functions.

**Pros**:
- Faster (no spawn overhead)
- Shared memory (easy state management)

**Cons**:
- No isolation
- No hot reload
- Restarts affect all routes

**Decision**: Rejected. This is what we're trying to avoid.

---

### Alternative 4: Serverless (AWS Lambda-style)

**Approach**: Each route as a cloud function.

**Pros**:
- Complete isolation
- Auto-scaling
- No server management

**Cons**:
- Requires cloud provider
- Cold start issues
- Cost per request

**Decision**: Different use case. Swiftlets is self-hosted.

---

## Future Enhancements

### 1. Process Pooling (Planned)

Keep processes alive and reuse them:

```
Request 1 → Spawn Process A → Response → Keep alive (30s)
Request 2 → Reuse Process A → Response → Keep alive (30s)
Request 3 → Reuse Process A → Response → Terminate after idle
```

**Benefits**:
- Eliminate spawn overhead for frequent routes
- Still maintain isolation (one route = one pool)
- Configurable per-route

**Implementation**: Track idle processes, reuse if available, spawn if needed.

---

### 2. Multi-Language Support (Future)

Support non-Swift executables:

```bash
# Python swiftlet
src/api/users.py → bin/api/users (Python script)

# Go swiftlet
src/analytics.go → bin/analytics (Go executable)
```

**Requirements**:
- Executable must read JSON from stdin
- Executable must write JSON to stdout
- Same protocol as Swift swiftlets

---

### 3. WASM Execution (Research)

Compile swiftlets to WebAssembly:

```
src/index.swift → bin/index.wasm → WasmRuntime
```

**Benefits**:
- Sandboxing (security)
- Smaller binaries
- Platform-independent

**Challenges**:
- Swift to WASM tooling still maturing
- WASI limitations

---

## Debugging Tips

### Run Swiftlet Directly

```bash
# Create a test request
echo '{
  "method": "GET",
  "path": "/project",
  "query": {"id": "weatherapp"},
  "headers": {},
  "cookies": {},
  "body": null
}' | bin/project

# See the response
```

### Check Build Logs

```bash
# Build with verbose output
./build-site sites/my-site --verbose

# Watch build directory
ls -lh sites/my-site/bin/
```

### Trace Server Requests

```bash
# Server logs show spawn/response times
./run-site sites/my-site

# Output:
# [INFO] GET /project → bin/project (12ms)
```

---

## Related Documents

- [Routing System](routing-system.md) - How routes map to executables
- [Project Organization](project-organization.md) - Directory structure rationale
- [../tech-notes/build-system-internals.md](../tech-notes/build-system-internals.md) - How compilation works
- [../tech-notes/performance-characteristics.md](../tech-notes/performance-characteristics.md) - Performance deep dive

---

## Summary

**The swiftlet executable model provides**:
- ✅ Complete isolation between routes
- ✅ Hot reload without server restarts
- ✅ Simple, understandable architecture
- ✅ Memory safety (no accumulation)
- ✅ Easy debugging (run executables directly)

**At the cost of**:
- ❌ ~7ms startup overhead per request
- ❌ Larger disk usage (each route is ~15MB)
- ❌ No shared memory between routes

**This trade-off is acceptable for**:
- Web applications (human-facing)
- Development/prototyping
- Low-to-medium traffic sites

**Future enhancements** (process pooling) will eliminate the startup overhead for production use while maintaining isolation benefits.

---

*Last updated: 2025-10-15*
