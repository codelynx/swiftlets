# Swiftlets Documentation

## Getting Started

- **[Alice's Story: Getting Started Guide](alice-story-getting-started.md)** - A beginner-friendly narrative guide to building and deploying your first Swiftlets site

## Core Documentation

- **[Project Structure](design/architecture/project-organization.md)** - Complete guide to the project layout and organization
- **[Architecture](design/architecture/swiftlet-executable-model.md)** - How Swiftlets works internally
- **[Configuration](CONFIGURATION.md)** - Server configuration and environment variables
- **[CLI Reference](CLI.md)** - Command-line interface documentation
- **[Routing](ROUTING.md)** - How routing works in Swiftlets
- **[Routing Internals](design/architecture/routing-system.md)** - Technical details of the routing system
- **[Static Files](STATIC-FILES.md)** - Static file serving capabilities and configuration
- **[Site Management](SITE-MANAGEMENT.md)** - Managing Swiftlets sites

## SwiftUI-Style API

- **[SwiftUI API Implementation](design/api/swiftui-style-implementation.md)** - Complete guide to the SwiftUI-inspired API with property wrappers
- **[SwiftUI API Reference](design/api/swiftui-style-reference.md)** - API reference for all protocols, property wrappers, and types
- **[SwiftUI API Migration Guide](design/api/swiftui-style-migration.md)** - How to migrate from traditional to SwiftUI-style API
- **[SwiftUI API Summary](design/api/swiftui-style-summary.md)** - Quick overview of the new API
- **[Final Review](design/api/swiftui-style-review.md)** - Comprehensive review of implementation and known issues

## Shared Components

- **[Shared Components Guide](shared-components-guide.md)** - How to use the hierarchical shared components system
- **[Shared Components Design](design/features/shared-components-design.md)** - Design documentation for shared components
- **[Hierarchical Components](design/features/shared-components-hierarchy.md)** - Understanding the hierarchical component system
- **[File-Based Components](design/features/shared-components-file-based.md)** - File-based discovery approach

## Development Guides

- **[HTML Elements Reference](html-elements-reference.md)** - Complete list of HTML elements and modifiers
- **[Sites Organization](design/architecture/sites-directory-structure.md)** - How to structure sites
- **[Resources & Storage](resources-programming-guide.md)** - SwiftletContext API for resources and storage (in development)
- **[Resources Proposal](swiftlet-resources-proposal.md)** - Original resources & storage proposal

## Deployment

- **[Deployment Overview](deployment-overview.md)** - Comprehensive guide to all deployment options
- **[Docker Container Deployment](container-deployment.md)** - Production deployment with Docker
- **[AWS EC2 Deployment](aws-ec2-deployment.md)** - Traditional server deployment on EC2
- **[Deployment Scripts](../deploy/README.md)** - Ready-to-use deployment scripts

## Troubleshooting

- **[Build Troubleshooting](BUILD-TROUBLESHOOTING.md)** - Solutions for common build issues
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