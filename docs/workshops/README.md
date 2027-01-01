# Swiftlets Workshops

Hands-on training materials for learning Swiftlets web development.

## Available Workshops

### Getting Started: Build Your Portfolio with Swift
**Level**: Beginner
**Duration**: 60-75 minutes
**Topics**: File-based routing, SwiftUI-style API, HTML DSL, forms, cookies, server architecture

Learn Swiftlets by following Ben, an iOS developer building his portfolio website. The workshop uses a story-based approach in Part 1 to teach practical skills, then dives into technical architecture in Part 2 to explain how everything works behind the scenes.

**View**: [Slides](getting-started/slides.md) | [Proposal](../plans/workshop-getting-started.md)
**Example**: [sites/ben-portfolio/](../../sites/ben-portfolio/)

---

## For Trainers

These workshops are designed for:
- Self-paced learning
- Instructor-led training
- Developer onboarding
- Conference tutorials

### Using the Slides

**Local Preview**:
```bash
# Install Marp CLI (optional, can use npx)
npm install -g @marp-team/marp-cli

# Generate HTML (using npx, no install needed)
npx @marp-team/marp-cli docs/workshops/getting-started/slides.md \
  -o docs/workshops/getting-started/slides.html --html

# Or preview with live reload
npx @marp-team/marp-cli docs/workshops/getting-started/slides.md --preview
```

**VS Code**:
1. Install [Marp for VS Code](https://marketplace.visualstudio.com/items?itemName=marp-team.marp-vscode)
2. Open `slides.md`
3. Click "Open Preview to the Side"

### Running Workshop Examples

```bash
# Build the example site
./build-site sites/ben-portfolio

# Run the server
./run-site sites/ben-portfolio

# Or combined
./run-site sites/ben-portfolio --build

# Visit http://localhost:8080
```

### Creating New Workshops

1. Create directory: `docs/workshops/my-workshop/`
2. Add `slides.md` with Marp frontmatter
3. Create example site in `sites/my-workshop/`
4. Generate HTML with Marp CLI
5. Update this README

**Template frontmatter**:
```markdown
---
marp: true
theme: default
class: invert
paginate: true
backgroundColor: #1a1a1a
color: #e0e0e0
header: 'Swiftlets Workshop'
footer: 'Your Workshop Title | swiftlets.dev'
---
```

---

## Workshop Format

Each workshop includes:
- **slides.md**: Marp-formatted presentation source
- **slides.html**: Generated standalone HTML (for offline use)
- **README.md** (optional): Instructor notes, exercises, resources
- **Example site**: Runnable code in `sites/` directory

## Prerequisites

Participants should have:
- macOS or Linux
- Swift 6.0+ installed
- Basic Swift knowledge
- Terminal familiarity

Workshops provide:
- Pre-built Swiftlets server
- Starter code templates
- Step-by-step guidance

## Contributing

Use the [getting started slides](getting-started/slides.md) as an example. See [Contributing](../../README.md#contributing) for local build and test commands.

---

*Powered by [Marp](https://marp.app/) - Markdown Presentation Ecosystem*
