# Contributing

Thank you for helping! This page explains what we accept and how to submit it.

## Core values

- **Preservation**: The source code as originally provided is available on the [Archive.org page](https://archive.org/details/dungeons-of-infinity-src-1.2.1), including its original structure and files that are omitted from the maintained Git repository.
- **Stable version**: The Git repository has a dedicated [`stable/1.2.1` branch](https://github.com/zdoi-devs/dungeons-of-infinity/tree/stable/1.2.1), corresponding to the version we received. This branch is organized in a community-maintained format for preservation. The original version compiles with GameMaker **IDE 2024.13.1.193 / Runtime 2024.13.1.242**.
- **Ongoing maintenance**: The maintained version will be ported to and maintained on the latest version of GameMaker. The goal is to keep the existing source functional and maintainable. Once [GMRT](https://gamemaker.io/en/blog/gmrt-update) is released, we will work on updating the codebase to run on that framework. Until then it will compile with [GMS2](https://gamemaker.io/en/blog/lts-2026-release).
- **Mods/New content**: There are plans to add Mod support but for now, the focus is on preservation. Any explicitly-new content should ideally be developed as a mod pack, or otherwise as a fork of this repository, rather than being mixed into the preserved source.
- **AI tools**: AI may help with the code, but it must not take over development. Art, music, writing, maps and design are made by people, and a person makes, understands and tests every change. See [AI tools](#ai-tools) for what we accept.

We cannot control what people do in their own forks, but **we ask everyone to respect Justin's original vision and keep the creative work human-made**.

## The rules

1. **Follow the [code style](CODE_STYLE.md).** Code that does not match the rest of the project will be sent back.
2. **Understand what you submit.** You must be able to explain what your code does and why, at least in general terms. Reviewers will ask.
3. **Document it.** Every function has a JSDoc comment, and complex parts have inline comments.
4. **Make your commits yourself.** Every commit is made by a person, never by an AI tool or bot. See [AI tools](#ai-tools).
5. **Write informative commits**, so reviewers can follow your work.
6. **Keep it small.** One Pull Request solves one problem. Do not mix a fix with a cleanup.

## Workflow

1. Fork the repository and create a *feature branch* from `ce-unstable`.
2. Read the [project structure](docs/PROJECT_STRUCTURE.md) to find the right place for your change.
3. Set up your editor with the [shared settings](CODE_STYLE.md#editor-settings).
4. Make your change and test it in the game. See [Building](BUILDING.md).
5. Look at your own diff before you commit. GameMaker likes to change files you did not touch. Leave those out.
6. Open a Pull Request into **`ce-unstable`** and fill in the template.
7. Zdoi staff review every Pull Request by hand. Expect questions and requests for changes.

After that, staff move the change through the [branches](BRANCHES.md) until it is released.

## Commits

A reviewer should understand a commit without asking you. Describe what changes for the game or for developers, and why.

```
Fix bombs hurting Link on the other floor

The explosion only checked the distance to Link, not his floor. Compare
floor_level first, like the other collision checks do.
```

- Start with a verb: "Fix", "Add", "Remove", "Rename", "Document".
- Keep the first line under 72 characters. Leave the second line empty.
- Explain the reason in the text below, unless it is obvious. Mention the issue number if there is one.
- Make one commit per step. Put renames and moved files in their own commit, so real changes do not get lost between them.

| Not helpful | Better |
|-------------|--------|
| `fix` | `Fix crash when the bomb bag is empty` |
| `Update obj_link` | `Stop Link from dashing while he carries a pot` |
| `changes from review` | `Use the item class enum in shop prices` |

## Before you open a Pull Request

- [ ] The game compiles, and I tested the change in the game.
- [ ] Old save files still load.
- [ ] The code follows the code style, and names are in the right style.
- [ ] Every new or changed function has a correct JSDoc comment.
- [ ] Complex parts have inline comments.
- [ ] There is no leftover debug code and no commented-out code.
- [ ] The diff only contains files that belong to the change.
- [ ] I can explain every part of the change.

## AI tools

AI tools may help you with the code. They must not take over development.

| Accepted | Not accepted |
|----------|--------------|
| Searching and explaining the code | AI-generated art, music, story, dialogue or maps |
| Writing and rewriting documentation | New items, enemies, characters or places designed by AI |
| Formatting, and rewriting data schemas | Visual overhauls made with AI, such as an "HD-2D" version of the game |
| Help with the code for a fix or feature that a person designed and directs, such as local co-op | Ports made by AI, such as a handheld port based on an old version of the code |

If you are not sure where your idea fits, ask us before you start. If you use an AI tool:

- **The tool must not commit, push or open Pull Requests.** You do that yourself, after you have read and tested everything.
- **You are the author.** You are responsible for every line and must be able to explain it. "The AI wrote it" is not an answer in a review.
- **Tell us.** Say in the Pull Request what you used it for.

Instructions for the tools themselves are in [AGENTS.md](AGENTS.md).
