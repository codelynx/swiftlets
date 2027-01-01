# Swiftlets Design Documentation

This section contains design documents, architecture decisions, and technical notes that explain **why** and **how** Swiftlets works.

## For Contributors & Maintainers

If you want to understand Swiftlets' design decisions, contribute features, or maintain the codebase, start here.

---

## Documentation Categories

### 📐 [Architecture](architecture/)
Core system architecture and design philosophy.

**What's inside**:
- Process-per-route executable model
- Routing system design
- Project organization rationale
- CGI-inspired architecture

**Read if you want to**:
- Understand the overall system design
- Learn why Swiftlets works the way it does
- Contribute to core architecture

---

### ⚡ [Features](features/)
Feature-specific design documents.

**What's inside**:
- Shared components system
- Hot reload mechanism
- Static binary builds
- Resource & storage system

**Read if you want to**:
- Implement new features
- Understand existing feature design
- Debug feature-specific issues

---

### 🎯 [API Design](api/)
API architecture and design rationale.

**What's inside**:
- SwiftUI-style API design
- Property wrapper implementations
- HTML DSL architecture
- Builder patterns

**Read if you want to**:
- Understand the API design
- Extend the API safely
- Maintain backward compatibility

---

### 🔧 [Technical Notes](tech-notes/)
Deep technical investigations and implementation details.

**What's inside**:
- Build system internals
- Docker build process
- Platform-specific considerations
- Swift compiler limitations & workarounds

**Read if you want to**:
- Solve complex technical problems
- Optimize performance
- Port to new platforms

---

### 💡 [Proposals](proposals/)
Future feature proposals and RFCs.

**What's inside**:
- Proposed features not yet implemented
- Design alternatives under consideration
- Community feature requests

**Read if you want to**:
- Propose new features
- Discuss design alternatives
- Understand the roadmap

---

## Navigation Guide

### I want to...

**Understand the big picture**
→ Start with [architecture/README.md](architecture/README.md)

**Learn about a specific feature**
→ Browse [features/](features/)

**Understand the API**
→ Read [api/README.md](api/README.md)

**Solve a technical problem**
→ Check [tech-notes/](tech-notes/)

**Propose a new feature**
→ See [proposals/README.md](proposals/README.md)

---

## Design Principles

Swiftlets follows these core principles:

1. **Simplicity First**: Choose simple solutions over clever ones
2. **Type Safety**: Leverage Swift's type system for safety
3. **Familiar Patterns**: Use SwiftUI-like syntax iOS developers know
4. **Isolation**: Each route is independent (process-per-route)
5. **Local iteration**: Rebuild Swift pages and refresh the browser without restarting the server
6. **Cross-Platform**: Work on macOS and Linux identically

See [the project mission](../mission.md) for details.

---

## Document Status

### Completed
- ✅ SwiftUI-style API design
- ✅ Shared components system
- ✅ Routing architecture

### In Progress
- 🚧 Resources & storage API
- 🚧 Session management
- 🚧 Middleware system

### Proposed
- 💭 Database integration patterns
- 💭 Plugin architecture
- 💭 Multi-language swiftlet support

---

## Contributing

### Adding Design Documents

1. **Choose the right category**:
   - Architecture: System-wide design
   - Features: Specific functionality
   - API: Public interfaces
   - Tech Notes: Implementation details
   - Proposals: Future features

2. **Create your document**:
   ```bash
   # Use descriptive names
   docs/design/features/your-feature-name.md
   ```

3. **Update the category README**:
   Add an entry to the relevant README.md

4. **Cross-reference**:
   Link to related documents

### Document Template

```markdown
# Feature/Component Name

**Status**: [Proposed | In Progress | Implemented]
**Author**: Your Name
**Created**: YYYY-MM-DD
**Updated**: YYYY-MM-DD

## Overview
Brief description (2-3 sentences)

## Problem
What problem does this solve?

## Design
How does it work?

## Implementation
Key implementation details

## Trade-offs
What are the pros and cons?

## Alternatives Considered
What other approaches were considered?

## References
Links to related documents
```

---

## Related Documentation

- **User Guides**: [../guides/](../guides/) - How to use Swiftlets
- **Workshops**: [../workshops/](../workshops/) - Hands-on training
- **Plans**: [../plans/](../plans/) - Project planning documents
- **Archive**: [../archive/](../archive/) - Historical design evolution

---

## Quick Links

**New Contributors**:
1. Read [architecture/swiftlet-executable-model.md](architecture/swiftlet-executable-model.md)
2. Read [architecture/routing-system.md](architecture/routing-system.md)
3. Browse [features/](features/) for specific functionality

**Feature Developers**:
1. Check [features/](features/) for similar features
2. Read the [proposal process](proposals/README.md#proposal-process)
3. Review [api/](api/) for API extension guidelines

**Maintainers**:
1. Review all architecture documents
2. Keep tech-notes up to date
3. Evaluate proposals regularly

---

*Last updated: 2025-10-15*
