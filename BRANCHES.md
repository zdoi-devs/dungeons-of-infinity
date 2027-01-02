# Branches

## How a change is released

```
feature branch  ->  ce-unstable  ->  ce-stable  ->  main  ->  Release
```

1. A *feature branch* is merged into `ce-unstable` with a Pull Request.
2. `ce-unstable` is merged into `ce-stable` with a Pull Request.
3. `ce-stable` is merged into `main` with a Pull Request.
4. `main` creates a Release.

Contributors only do the first step. Zdoi staff review every Pull Request and do the rest. See [Contributing](CONTRIBUTING.md).

## Overview

* `main`
  * *Community Edition* maintaining of the base code with bugfixes and mod support
  * Intended to compile, run & build on the latest version of [GameMaker](https://gamemaker.io)
  * Should be stable code
  * Will eventually be ported to *GMRT* target

* `ce-stable`
  * Pre-release staging for `main`
  * Should be stable code

* `ce-unstable`
  * Staging for `ce-stable`
  * Target for community-provided Pull Requests
  * Likely unstable code

* *feature branches*
  * Development branches of bleeding-edge ideas
  * Likely unstable code

* `stable/1.2.1`
  * Source code given to the community by Justin Bohemier
  * Uses *GMS2* target
  * See [ReadMe](README.md#gamemaker-versions) for GameMaker IDE & Runtime versions
