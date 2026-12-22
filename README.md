# Wouter van Wijk — Hugo site with the LoveIt theme

Personal site + blog. Two domains from one repo:

- **English** → [wouter.info](https://wouter.info)
- **Dutch** → [woutervanwijk.nl](https://woutervanwijk.nl)

Built with [Hugo](https://gohugo.io) and the [LoveIt theme](https://hugoloveit.com)
(v0.4.4, vendored in `themes/LoveIt`). Fully static: no database, no CMS.
Content is Markdown; the theme provides search (Fuse.js), dark mode, tag/category
pages, RSS, JSON-LD SEO, and reading-time/TOC on posts.

## Requirements

- **Hugo 0.146+** (developed against 0.172.4): `brew install hugo`
- **Dart Sass 1.63+** — LoveIt compiles its SCSS with `css.Sass`, which shells out
  to the `sass` executable:
  - `brew install sass/sass/sass`, or
  - download a prebuilt binary from [dart-sass releases](https://github.com/sass/dart-sass/releases)
    and add the directory containing `sass` to your `PATH`.
  - Verify with `hugo env` — it should list the dart-sass transpiler.

## Quick start

```sh
make serve-en   # English preview at http://localhost:1313
make serve-nl   # Dutch preview
make build      # builds public-en/ and public-nl/
```

(`make serve-*` passes `-D`, so draft posts are included while previewing.)

The build commands look unusual on purpose:

```sh
hugo -e production --config "config/_default/hugo.toml,config/en/hugo.toml" -d public-en --minify
hugo -e production --config "config/_default/hugo.toml,config/nl/hugo.toml" -d public-nl --minify
```

`-e production` keeps `hugo.IsProduction` true, so the theme enables asset
fingerprinting/SRI and its production robots.txt. `--config` then merges the shared
config with the per-language config (which sets `baseURL`, `defaultContentLanguage`
and `disableLanguages`). Those three keys deliberately live **only** in
`config/en/hugo.toml` and `config/nl/hugo.toml`, not in `config/_default/`.

## Writing a blog post

Posts live in `content/posts/`. A post in both languages is two files with the
**same slug**:

```
content/posts/my-post.en.md
content/posts/my-post.nl.md
```

```markdown
---
title: "My post"
date: 2026-12-21
slug: "my-post"
tags: ["some-tag"]
categories: ["notes"]
description: "Used for SEO and link previews."
draft: true
---

Intro paragraph, shown as the summary on list pages.

<!--more-->

Rest of the post.
```

- `draft: true` means the post is not built; remove the line or set `false` to publish.
- `<!--more-->` marks where the summary ends.
- Keep the slug identical in both languages: the language switcher and `hreflang`
  tags link to the same path on the other domain.
- For a page that exists in only one language, set `alternate: false` in its front
  matter to hide the language switcher and `hreflang` tags.
- Tags and categories get automatic overview pages under `/tags/` and `/categories/`.
- The theme supports shortcodes for images, math (KaTeX), diagrams (Mermaid/Pele),
  music, maps and more — see https://hugoloveit.com/categories/documentation/.
  Comments and share buttons are disabled in the config; enable them under
  `params.page.comment` / `params.page.share` if you want them.

## How the two domains work

One repo, two production builds, one per language:

| Build   | Output       | Domain            |
|---------|--------------|-------------------|
| English | `public-en/` | wouter.info       |
| Dutch   | `public-nl/` | woutervanwijk.nl  |

`config/_default/hugo.toml` holds the shared config (including all LoveIt params);
`config/en/` and `config/nl/` override `baseURL`, `defaultContentLanguage` and
`disableLanguages`. Each build renders only one language at the root, so both
domains have clean URLs without an `/en/` or `/nl/` prefix.

Because Hugo translations don't exist across these separate builds, four small
files in `layouts/` bridge the two domains (see below).

## Project structure

```
config/
  _default/hugo.toml     shared config + all LoveIt params (based on the theme's exampleSite)
  en/hugo.toml           baseURL, defaultContentLanguage, disableLanguages for English
  nl/hugo.toml           same for Dutch
content/
  _index.en.md / .nl.md  bio paragraph shown on the home page under the profile
  posts/                 blog posts (.en.md / .nl.md pairs)
  about.en.md / .nl.md   experience + contact
  projects.en.md / .nl.md  project list
  archive.en.md / .nl.md   journalism archive
layouts/_partials/       theme overrides (see below)
static/                  legacy project pages, PDFs, images, icons — served verbatim
themes/LoveIt/           vendored theme (v0.4.4)
Dockerfile               multi-stage build: Hugo + Dart Sass + nginx (used by Dokploy)
Makefile                 build/serve shortcuts
```

## Theme overrides — re-apply after theme updates

Only four files outside the theme modify its behavior:

1. `layouts/_partials/header.html` — copy of the theme's header with one added line
   (`partial "domain-switcher.html"`) in the desktop and mobile menus.
2. `layouts/_partials/head/link.html` — copy of the theme's file with the
   `.IsTranslated` condition removed, so the hreflang partial is called on every page.
3. `layouts/_partials/head/hreflang.html` — renders `hreflang` en/nl/x-default links
   to the same path on both domains (the theme's version relies on Hugo translations).
4. `layouts/_partials/domain-switcher.html` — our own partial (new file): the NL/EN
   link in the header, pointing to the same path on the other domain.

When updating the theme, diff files 1 and 2 against the new theme versions and
re-apply the one-line changes. Everything else lives in config or content.

## Deploying on Dokploy

The `Dockerfile` builds one language and serves it with nginx on port 80. It
installs pinned versions of Hugo (`HUGO_VERSION`) and Dart Sass (`DART_SASS_VERSION`,
musl build for Alpine). Create **two applications** from this repo:

1. **App "wouter-info"**: Docker build with build arg `LANGUAGE=en`, domain `wouter.info`
2. **App "woutervanwijk-nl"**: Docker build with build arg `LANGUAGE=nl`, domain `woutervanwijk.nl`

Both rebuild on every push. Note: the Dockerfile has not been test-built (no Docker
daemon available while scaffolding), but the exact Hugo command it runs is verified
locally, and the Dart Sass download URL pattern matches the official release assets.

## Updating the theme

The theme is vendored (not a git submodule or Hugo Module), so builds need no Go and
no network beyond the initial clone. To update: download the new release zip from
https://github.com/dillonzq/LoveIt/releases, replace `themes/LoveIt/` with it, and
re-apply the overrides listed above. Alternative: switch to Hugo Modules
(`hugo mod get github.com/dillonzq/LoveIt`) — that requires Go locally and in the
Docker build.

Note: `themes/LoveIt/assets/lib` is ~30 MB of third-party JS libraries, self-hosted
so the site makes no third-party requests. Pages load only the libraries their
features need. If repo size ever matters, the theme can load them from a CDN instead
(`params.cdn`).

## What was converted from the old Gatsby build (`dist/`)

- Homepage bio, experience (7 positions), projects (17 items) and the journalism
  archive (13 clips) — now plain Markdown pages (`content/about.*.md`,
  `content/projects.*.md`, `content/archive.*.md`)
- Legacy project pages (`pimusicbox/`, `zoekplus/`, `folderview/`, `providerbrowser/`,
  `meetingtime/`, `dynamic_desktop/`), `docs/`, `img/`, `icons/`, PDFs and XML files —
  copied verbatim to `static/`, so their old URLs keep working on both domains
- Blog: new `content/posts/` section with one example post in English and Dutch

Not converted: the old "pensieve" posts in `dist/` are demo content from the Gatsby
theme (originally by Tania Rascia), not your own writing; Gatsby machinery (JS
bundles, page-data, service worker) is obsolete.

## Review these assumptions

- The Dutch texts (UI, home profile subtitle, example post, page intros) are my
  translations — adjust them to your own voice. The theme itself ships Dutch i18n.
- Project descriptions and some job descriptions are original mixed English/Dutch
  text and appear as-is on both domains.
- Footer "since" year is set to 2001 (`params.footer.since`) — edit as you like.
- Some project links still point to `http://www.woutervanwijk.nl/...` (the old
  site) — update them in `content/projects.*.md`.
- The home avatar is `/img/me.webp`, a photo recovered from the old build. Change or
  remove `params.home.profile.avatarURL` (three places: global + both language
  blocks) if you want a different photo or none.
- Project cover images live in `static/img/projects/` and are embedded in
  `content/projects.*.md` (17 images, largest available versions from the old build).
- `dist/` (the old Gatsby build) has been removed from the working tree to declutter;
  it is still fully recoverable from git history (`git checkout -- dist`).
