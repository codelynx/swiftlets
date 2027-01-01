# Swiftlets Documentation

Welcome to the Swiftlets documentation! This documentation is organized into two main sections:

- **[Design Documentation](design/)** - Architecture, feature designs, API design, technical notes, and proposals for contributors and maintainers
- **[User Guides](guides/)** - Getting started, reference documentation, advanced topics, deployment, and troubleshooting for users

## Quick Navigation

**For Beginners:**
- Start with [Workshops](workshops/) → [Getting Started Guide](guides/getting-started/alice-story.md)

**For Users:**
- [Reference Documentation](guides/reference/) - CLI, configuration, routing, HTML elements
- [Deployment Guides](guides/deployment/) - Docker, EC2, production
- [Troubleshooting](guides/troubleshooting/) - Common issues and solutions

**For Contributors:**
- [Architecture](design/architecture/) - System design and principles
- [Feature Designs](design/features/) - Implementation details
- [API Design](design/api/) - SwiftUI-style API documentation

**For Maintainers:**
- [Tech Notes](design/tech-notes/) - Deep technical knowledge
- [Proposals](design/proposals/) - Feature RFCs
- [Project Plans](plans/) - Planning documents

---

## Getting Started

- **[Alice's Story: Getting Started Guide](guides/getting-started/alice-story.md)** - A beginner-friendly narrative guide to building and deploying your first Swiftlets site

## Core Documentation

- **[Project Structure](design/architecture/project-organization.md)** - Complete guide to the project layout and organization
- **[Architecture](design/architecture/swiftlet-executable-model.md)** - How Swiftlets works internally
- **[Configuration](guides/reference/configuration.md)** - Server configuration and environment variables
- **[CLI Reference](guides/reference/cli.md)** - Command-line interface documentation
- **[Routing](guides/reference/routing.md)** - How routing works in Swiftlets
- **[Routing Internals](design/architecture/routing-system.md)** - Technical details of the routing system
- **[Static Files](guides/reference/static-files.md)** - Static file serving capabilities and configuration
- **[Site Management](guides/reference/site-management.md)** - Managing Swiftlets sites

## SwiftUI-Style API

- **[SwiftUI API Implementation](design/api/swiftui-style-implementation.md)** - Complete guide to the SwiftUI-inspired API with property wrappers
- **[SwiftUI API Reference](design/api/swiftui-style-reference.md)** - API reference for all protocols, property wrappers, and types
- **[SwiftUI API Migration Guide](design/api/swiftui-style-migration.md)** - How to migrate from traditional to SwiftUI-style API
- **[SwiftUI API Summary](design/api/swiftui-style-summary.md)** - Quick overview of the new API
- **[Final Review](design/api/swiftui-style-review.md)** - Comprehensive review of implementation and known issues

## Shared Components

- **[Shared Components Guide](guides/advanced/shared-components.md)** - How to use the hierarchical shared components system
- **[Shared Components Design](design/features/shared-components-design.md)** - Design documentation for shared components
- **[Hierarchical Components](design/features/shared-components-hierarchy.md)** - Understanding the hierarchical component system
- **[File-Based Components](design/features/shared-components-file-based.md)** - File-based discovery approach

## Development Guides

- **[HTML Elements Reference](guides/reference/html-elements.md)** - Complete list of HTML elements and modifiers
- **[Sites Organization](design/architecture/sites-directory-structure.md)** - How to structure sites
- **[Resources & Storage](guides/advanced/resources-storage.md)** - SwiftletContext API for resources and storage (in development)
- **[Resources Proposal](design/proposals/resources-storage-api.md)** - Original resources & storage proposal

## Deployment

- **[Deployment Overview](guides/deployment/README.md)** - Comprehensive guide to all deployment options
- **[Docker Container Deployment](guides/deployment/docker.md)** - Production deployment with Docker
- **[AWS EC2 Deployment](guides/deployment/aws-ec2.md)** - Traditional server deployment on EC2
- **[Production Deployment](guides/deployment/production.md)** - Production deployment checklist
- **[Deployment Scripts](../deploy/README.md)** - Ready-to-use deployment scripts

## Troubleshooting

- **[Build Troubleshooting](guides/troubleshooting/build-errors.md)** - Solutions for common build issues
- **[Complex Expressions](design/tech-notes/swift-compiler-complexity.md)** - Handling Swift compiler limitations

## Documentation Management

- **[Documentation Plan](DOCUMENTATION-PLAN.md)** - Future documentation structure
- **[Documentation Updates](DOCUMENTATION-UPDATES.md)** - Recent documentation changes

## Archived Documentation

Historical and reference documentation has been organized into the `archive/` directory:

- `archive/poc/` - Proof of concept documents
- `archive/implementation-plans/` - Completed implementation plans
- `archive/webbin/` - Old webbin routing system documentation
- `archive/swiftui-api-history/` - SwiftUI API design evolution
- `archive/shared-components-poc/` - Shared components POC explorations

The `obsolete/` directory contains older design documents that predate the archive system.