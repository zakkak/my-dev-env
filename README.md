# My Development Environment

A containerized development environment for Java/GraalVM development work, designed to work with [NVIDIA/OpenShell](https://github.com/NVIDIA/OpenShell).

## Overview

This repository provides a Fedora-based container image pre-configured with:

- **Build Tools**: GCC, CMake, Make, and other essential development tools
- **Java Development**: Multiple JDK versions (21, 25) via Adoptium
- **SDKman**: For managing Maven and other JVM tools
- **Development Tools**: Git, Git LFS, GitHub CLI, Emacs, Ripgrep
- **Languages**: Python 3, Node.js, Go

## First-Run Setup

On the first interactive shell session, the container automatically:

1. Clones configured project repositories (Mandrel, MX, Mandrel Packaging, Quarkus)
2. Sets up Git remotes and worktrees
3. Creates a flag file (`~/.first-run-complete`) to prevent re-running

Subsequent sessions skip this setup automatically.

## Usage with OpenShell

This container is designed to be used with NVIDIA's OpenShell for AI-assisted development:

```bash
# Build the image
podman build -t my-dev-env .

# Run with OpenShell
# (Follow OpenShell documentation for integration)
```

## Directory Structure

- `scripts/` - Setup scripts for JDK installation and project cloning
- `Containerfile` - Container image definition
