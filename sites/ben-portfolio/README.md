# Ben's Portfolio - Workshop Example

Example site for the "Build Your Portfolio with Swift" workshop.

## Overview

This is a complete portfolio website demonstrating Swiftlets features:
- File-based routing
- SwiftUI-style property wrappers (`@Query`, `@Cookie`, `@FormValue`)
- Type-safe HTML generation
- Forms and state management

## Pages

- `/` - Homepage (simple hello world)
- `/about` - About page with navigation
- `/project` - Dynamic project pages with query parameters
- `/contact` - Contact form with theme toggle (cookies)

## Build and Run

```bash
# From the swiftlets root directory
./build-site sites/ben-portfolio
./run-site sites/ben-portfolio

# Or combined
./run-site sites/ben-portfolio --build

# Visit http://localhost:8080
```

## Try These URLs

- `http://localhost:8080/` - Homepage
- `http://localhost:8080/about` - About page
- `http://localhost:8080/project?id=weatherapp` - Weather app project
- `http://localhost:8080/project?id=taskmanager` - Task manager project
- `http://localhost:8080/project?id=weatherapp&highlight=yes` - Highlighted
- `http://localhost:8080/contact` - Contact form
- `http://localhost:8080/contact?set-theme=dark` - Dark theme

## Workshop

This example is part of the **"Build Your Portfolio with Swift"** workshop.

See the workshop materials at:
- **Slides**: [docs/workshops/getting-started/slides.md](../../docs/workshops/getting-started/slides.md)
- **Proposal**: [docs/plans/workshop-getting-started.md](../../docs/plans/workshop-getting-started.md)

## License

MIT
