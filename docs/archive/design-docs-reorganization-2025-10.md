# Design Documentation Reorganization Plan

**Status**: Proposal
**Created**: 2025-10-15
**Purpose**: Organize design, architecture, and technical documents into a clear structure

---

## Overview

This plan reorganizes Swiftlets documentation to separate design/architecture documents from user guides, making it easier to understand system design decisions and navigate technical documentation.

---

## Proposed Structure

```
docs/
├── design/                    # NEW: Design & architecture documents
│   ├── architecture/          # System architecture & core design
│   ├── features/              # Feature-specific designs
│   ├── api/                   # API design documents
│   ├── tech-notes/            # Technical implementation notes
│   └── proposals/             # Feature proposals & RFCs
├── guides/                    # User-facing guides (rename from root)
│   ├── getting-started/
│   ├── deployment/
│   ├── reference/
│   ├── troubleshooting/
│   └── advanced/              # Advanced user guides
├── workshops/                 # Workshop materials (existing)
├── plans/                     # Project plans (existing)
└── archive/                   # Historical documents (existing)
```

---

## Category Definitions

### 1. `docs/design/architecture/`
**Purpose**: Core system architecture and overall design philosophy

**Characteristics**:
- Explains "why" decisions were made
- System-wide architectural patterns
- High-level component interactions
- Design principles and philosophies

**Target Audience**: Contributors, maintainers, architects

**Documents to move here**:
- `swiftlet-architecture.md` → `architecture/swiftlet-executable-model.md`
  - Core architecture: process-per-route model
- `routing-internals.md` → `architecture/routing-system.md`
  - How routing resolution works internally
- `project-structure.md` → `architecture/project-organization.md`
  - Overall project layout rationale
- `sites-organization.md` → `architecture/sites-directory-structure.md`
  - Site organization principles

**New documents needed**:
- `architecture/README.md` - Architecture overview and index
- `architecture/design-principles.md` - Core design principles
- `architecture/comparison-with-alternatives.md` - Why not PHP/Node/Rails?
- `architecture/visual-overview.md` - Visual diagram of system architecture (recommended)

---

### 2. `docs/design/features/`
**Purpose**: Feature-specific design documents explaining implementation details

**Characteristics**:
- Focuses on individual features
- Explains design decisions for specific functionality
- Implementation approach and trade-offs
- May include code examples

**Target Audience**: Feature developers, contributors

**Documents to move here**:
- `shared-components-design.md` → `features/shared-components-design.md`
  - Hierarchical shared components system
- `hierarchical-shared-components.md` → `features/shared-components-hierarchy.md`
  - How component discovery works
- `file-based-shared-components.md` → `features/shared-components-file-based.md`
  - File-based approach details
- `static-linking-poc-results.md` → `features/static-binary-build.md`
  - Static linking implementation and results

**New documents needed**:
- `features/README.md` - Feature design index
- `features/hot-reload-mechanism.md` - How hot reload works
- `features/webbin-routing.md` - .webbin file format and resolution

---

### 3. `docs/design/api/`
**Purpose**: API design documents, especially the SwiftUI-style API

**Characteristics**:
- API design rationale
- Property wrapper implementations
- Builder pattern designs
- API evolution and versioning

**Target Audience**: Framework developers, API consumers

**Documents to move here**:
- `SWIFTUI-API-IMPLEMENTATION.md` → `api/swiftui-style-implementation.md`
  - Complete SwiftUI-style API implementation
- `SWIFTUI-API-REFERENCE.md` → `api/swiftui-style-reference.md`
  - API reference documentation
- `SWIFTUI-API-MIGRATION-GUIDE.md` → `api/swiftui-style-migration.md`
  - Migration from traditional to SwiftUI-style
- `SWIFTUI-API-SUMMARY.md` → `api/swiftui-style-summary.md`
  - Quick overview
- `SWIFTUI-API-FINAL-REVIEW.md` → `api/swiftui-style-review.md`
  - Final review and known issues

**Keep in archive** (historical evolution):
- `archive/swiftui-api-history/*` - Design journey and iterations

**New documents needed**:
- `api/README.md` - API design overview
- `api/html-dsl-design.md` - HTML DSL architecture
- `api/property-wrappers-implementation.md` - How @Query, @Cookie, etc. work
- `api/versioning-strategy.md` - API stability and versioning

---

### 4. `docs/design/tech-notes/`
**Purpose**: Technical implementation notes, investigations, and deep dives

**Characteristics**:
- In-depth technical explanations
- Performance investigations
- Build system details
- Platform-specific considerations

**Target Audience**: System developers, troubleshooters

**Documents to move here**:
- `DOCKER-DEPLOYMENT-SUMMARY.md` → `tech-notes/docker-build-process.md`
  - Docker build system technical details
- `ec2-deployment-notes.md` → `tech-notes/ec2-deployment-technical.md`
  - EC2-specific technical considerations
- `deployment-static-binaries.md` → `tech-notes/static-binary-deployment.md`
  - Static linking technical details
- `troubleshooting-complex-expressions.md` → `tech-notes/swift-compiler-complexity.md`
  - Swift type-checker limitations and workarounds

**New documents needed**:
- `tech-notes/README.md` - Technical notes index
- `tech-notes/build-system-internals.md` - How build-site works
- `tech-notes/platform-differences.md` - macOS vs Linux considerations
- `tech-notes/performance-characteristics.md` - Performance analysis

---

### 5. `docs/design/proposals/`
**Purpose**: Feature proposals and RFCs for future work

**Characteristics**:
- Forward-looking
- Proposals for new features
- Design alternatives
- Request for Comments (RFC) format

**Target Audience**: Project maintainers, contributors

**Documents to move here**:
- `swiftlet-resources-proposal.md` → `proposals/resources-storage-api.md`
  - Original proposal for SwiftletContext API (now implemented)

**New documents needed**:
- `proposals/README.md` - Proposal process and index
- `proposals/TEMPLATE.md` - RFC template

**Future proposals**:
- Session management system
- Database integration patterns
- Middleware system
- Plugin architecture
- Multi-language swiftlet support

---

## User-Facing Documentation: `docs/guides/`

### Structure
```
docs/guides/
├── getting-started/
│   ├── README.md              # Quick start
│   └── alice-story.md         # Narrative tutorial
├── deployment/
│   ├── README.md              # Deployment overview
│   ├── aws-ec2.md             # EC2 deployment
│   ├── docker.md              # Container deployment
│   └── production.md          # Production checklist
├── reference/
│   ├── cli.md                 # CLI reference
│   ├── configuration.md       # Server configuration
│   ├── routing.md             # Routing guide
│   ├── static-files.md        # Static file serving
│   ├── html-elements.md       # HTML DSL reference
│   └── site-management.md     # Site management
├── advanced/
│   ├── shared-components.md   # Hierarchical shared components
│   └── resources-storage.md   # Resources & storage API
└── troubleshooting/
    ├── README.md              # Common issues
    └── build-errors.md        # Build troubleshooting
```

### Documents to move to guides/
- `alice-story-getting-started.md` → `guides/getting-started/alice-story.md`
- `CLI.md` → `guides/reference/cli.md`
- `CONFIGURATION.md` → `guides/reference/configuration.md`
- `ROUTING.md` → `guides/reference/routing.md`
- `STATIC-FILES.md` → `guides/reference/static-files.md`
- `html-elements-reference.md` → `guides/reference/html-elements.md`
- `SITE-MANAGEMENT.md` → `guides/reference/site-management.md`
- `shared-components-guide.md` → `guides/advanced/shared-components.md`
- `resources-programming-guide.md` → `guides/advanced/resources-storage.md`
- `BUILD-TROUBLESHOOTING.md` → `guides/troubleshooting/build-errors.md`
- `aws-ec2-deployment.md` → `guides/deployment/aws-ec2.md`
- `container-deployment.md` → `guides/deployment/docker.md`
- `deployment-overview.md` → `guides/deployment/README.md`
- `PRODUCTION-DEPLOYMENT.md` → `guides/deployment/production.md`

---

## Documentation Strategy by Audience

### For Beginners
**Path**: `docs/workshops/` → `docs/guides/getting-started/`
- Start with workshop: "Build Your Portfolio with Swift"
- Follow Alice's story: narrative tutorial
- Read quick start guide

### For Users
**Path**: `docs/guides/`
- Reference documentation (CLI, routing, configuration)
- Deployment guides
- Troubleshooting

### For Contributors
**Path**: `docs/design/` + `docs/plans/`
- Architecture documents (understand the system)
- Feature design documents (learn implementation details)
- Proposals (contribute new features)

### For Maintainers
**Path**: `docs/design/` + `docs/archive/`
- Tech notes (deep technical knowledge)
- Design evolution (archived history)
- All of the above

---

## Migration Plan

### Phase 1: Create Structure (Week 1)
```bash
# Create directories
mkdir -p docs/design/{architecture,features,api,tech-notes,proposals}
mkdir -p docs/guides/{getting-started,deployment,reference,troubleshooting,advanced}

# Create README files for each section
```

### Phase 2: Move Design Documents (Week 2)
- Move architecture documents
- Move feature design documents
- Move API design documents
- Update all internal links

### Phase 3: Move User Guides (Week 3)
- Move getting-started guides
- Move deployment guides
- Move reference documentation
- Move troubleshooting guides

### Phase 4: Update Navigation (Week 4)
- Update main `docs/README.md`
- Update root `README.md`
- Add index files to each section
- Create cross-reference links

### Phase 5: Validation & Cleanup
- Verify all links work
- Check for orphaned documents
- Update external references (if any)
- Archive redundant documents

---

## Document Naming Conventions

### Design Documents
- Use descriptive names: `feature-name-design.md`
- Avoid acronyms in filenames: `swiftui-style-api.md` not `sui-api.md`
- Include context: `routing-system.md` not just `routing.md` (differentiates from guide)

### User Guides
- Use simple names: `cli.md`, `routing.md`, `deployment.md`
- Match common search terms
- Consistent with documentation site URLs

### Technical Notes
- Descriptive: `docker-build-process.md`
- Platform-specific: `ec2-deployment-technical.md`
- Problem-focused: `swift-compiler-complexity.md`

### Proposals
- RFC-style: `resources-storage-api.md`
- Feature name first: `session-management-proposal.md`
- Version if multiple iterations: `routing-v2-proposal.md`

---

## README Template for Each Section

```markdown
# [Section Name]

**Last Updated**: YYYY-MM-DD

Brief description of what this section contains.

## Contents

- Document 1: Brief description
- Document 2: Brief description

## Related Documentation

- Link to related sections
- Link to external resources

## For More Information

See [main documentation](../README.md) for overview.
```

---

## Benefits of This Structure

### Clarity
- Clear separation between design docs and user guides
- Easy to find relevant information based on role
- Consistent organization across sections

### Maintainability
- New documents have clear homes
- Easier to keep documentation up to date
- Reduces duplication

### Onboarding
- New contributors can understand design decisions
- Progressive disclosure (start simple, dig deeper)
- Clear learning path for different roles

### Searchability
- Related documents grouped together
- Logical hierarchy for documentation sites
- SEO-friendly structure (if/when docs are published)

---

## Implementation Checklist

### Preparation
- [ ] Create design directory structure
- [ ] Create guides directory structure
- [ ] Create README files for each section
- [ ] Backup current docs directory

### Migration
- [ ] Move architecture documents
- [ ] Move feature design documents
- [ ] Move API design documents
- [ ] Move tech notes
- [ ] Move proposals
- [ ] Move getting-started guides
- [ ] Move deployment guides
- [ ] Move reference documentation
- [ ] Move troubleshooting guides

### Link Updates
- [ ] Update internal cross-references
- [ ] Update main docs/README.md
- [ ] Update root README.md
- [ ] Update CONTRIBUTING.md (if exists)
- [ ] Verify all links with link checker

### Documentation
- [ ] Document new structure in docs/README.md
- [ ] Update documentation contribution guidelines
- [ ] Create visual structure diagram (both organization chart and architecture overview)
- [ ] Announce changes to contributors

### Validation
- [ ] Build documentation site (if exists)
- [ ] Check for broken links
- [ ] Review moved documents for context
- [ ] Get feedback from team

---

## Document Index (Full Map)

### Design Documents → New Location

**Architecture**:
- `swiftlet-architecture.md` → `design/architecture/swiftlet-executable-model.md`
- `routing-internals.md` → `design/architecture/routing-system.md`
- `project-structure.md` → `design/architecture/project-organization.md`
- `sites-organization.md` → `design/architecture/sites-directory-structure.md`

**Features**:
- `shared-components-design.md` → `design/features/shared-components-design.md`
- `hierarchical-shared-components.md` → `design/features/shared-components-hierarchy.md`
- `file-based-shared-components.md` → `design/features/shared-components-file-based.md`
- `static-linking-poc-results.md` → `design/features/static-binary-build.md`

**API**:
- `SWIFTUI-API-IMPLEMENTATION.md` → `design/api/swiftui-style-implementation.md`
- `SWIFTUI-API-REFERENCE.md` → `design/api/swiftui-style-reference.md`
- `SWIFTUI-API-MIGRATION-GUIDE.md` → `design/api/swiftui-style-migration.md`
- `SWIFTUI-API-SUMMARY.md` → `design/api/swiftui-style-summary.md`
- `SWIFTUI-API-FINAL-REVIEW.md` → `design/api/swiftui-style-review.md`

**Tech Notes**:
- `DOCKER-DEPLOYMENT-SUMMARY.md` → `design/tech-notes/docker-build-process.md`
- `ec2-deployment-notes.md` → `design/tech-notes/ec2-deployment-technical.md`
- `deployment-static-binaries.md` → `design/tech-notes/static-binary-deployment.md`
- `troubleshooting-complex-expressions.md` → `design/tech-notes/swift-compiler-complexity.md`

**Proposals**:
- `swiftlet-resources-proposal.md` → `design/proposals/resources-storage-api.md`

### User Guides → New Location

**Getting Started**:
- `alice-story-getting-started.md` → `guides/getting-started/alice-story.md`

**Reference**:
- `CLI.md` → `guides/reference/cli.md`
- `CONFIGURATION.md` → `guides/reference/configuration.md`
- `ROUTING.md` → `guides/reference/routing.md`
- `STATIC-FILES.md` → `guides/reference/static-files.md`
- `html-elements-reference.md` → `guides/reference/html-elements.md`
- `SITE-MANAGEMENT.md` → `guides/reference/site-management.md`

**Advanced**:
- `shared-components-guide.md` → `guides/advanced/shared-components.md`
- `resources-programming-guide.md` → `guides/advanced/resources-storage.md`
  - Active user guide for implemented SwiftletContext API

**Troubleshooting**:
- `BUILD-TROUBLESHOOTING.md` → `guides/troubleshooting/build-errors.md`

**Deployment**:
- `deployment-overview.md` → `guides/deployment/README.md`
- `aws-ec2-deployment.md` → `guides/deployment/aws-ec2.md`
- `container-deployment.md` → `guides/deployment/docker.md`
- `PRODUCTION-DEPLOYMENT.md` → `guides/deployment/production.md`

### Keep in Current Location
- `docs/plans/` - Project plans and proposals (already well-organized)
- `docs/workshops/` - Workshop materials (distinct from guides)
- `docs/archive/` - Historical documents (reference only)
- `docs/obsolete/` - Deprecated documents (for context)

### Root Documentation Files
- `docs/README.md` - Main documentation index (UPDATE)
- `docs/DOCUMENTATION-PLAN.md` - Documentation planning (→ `plans/documentation-strategy.md`)
- `docs/DOCUMENTATION-UPDATES.md` - Update log (→ `plans/documentation-changelog.md`)
- `docs/DOCUMENTATION-UPDATES-SUMMARY.md` - (merge with above)

---

## Future Enhancements

### Documentation Website
Once reorganized, structure is ready for:
- Static site generation (Swiftlets-powered!)
- Search functionality
- Version-specific documentation
- Interactive examples

### Contribution Guidelines
- Document naming conventions
- PR template for documentation changes
- Review process for design documents
- RFC process for proposals

### Automation
- Link checker CI
- Broken link detection
- Documentation coverage metrics
- Automated README generation

---

## Questions & Considerations

### Q: Should we keep flat structure in some sections?
**A**: Yes, within each category. Avoid deep nesting (max 2 levels).

### Q: What about documents that fit multiple categories?
**A**: Choose primary category, add cross-references in others.

### Q: How to handle documents in transition?
**A**: Keep redirects/symlinks temporarily, remove after 1-2 releases.

### Q: Should archive follow same structure?
**A**: No, archive can stay flat with dates. It's historical reference.

### Q: What about generated documentation?
**A**: Keep separate (e.g., `docs/api/` for auto-generated API docs).

---

## Success Metrics

- [ ] All design documents have clear categories
- [ ] No orphaned documents
- [ ] All internal links work
- [ ] Contributors can find design docs easily
- [ ] Users can find guides without confusion
- [ ] New documents have obvious homes
- [ ] Documentation site builds successfully

---

## Conclusion

This reorganization will:
1. **Separate concerns**: Design decisions vs. user guides
2. **Improve discoverability**: Role-based navigation
3. **Enable growth**: Clear structure for new documents
4. **Facilitate contributions**: Obvious place for new designs
5. **Support documentation website**: Ready for static generation

**Next Steps**:
1. Review this plan with team
2. Get feedback on proposed structure
3. Begin Phase 1 implementation
4. Iterate based on real-world usage

---

**Status**: Ready for review and discussion
**Author**: System
**Reviewers**: Project maintainers
**Implementation**: Gradual (5 phases over 1 month)
