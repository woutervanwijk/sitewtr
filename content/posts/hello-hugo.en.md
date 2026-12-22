---
title: "Hello, Hugo"
date: 2026-12-21
slug: "hello-hugo"
tags: ["meta", "hugo"]
description: "Why this site is now built with Hugo, and how the two languages work."
---

This site is now built with [Hugo](https://gohugo.io), a static site generator. No database, no server-side code: every page is a plain HTML file, built from Markdown.

<!--more-->

## Two domains, one repo

- English lives on [wouter.info](https://wouter.info)
- Dutch lives on [woutervanwijk.nl](https://woutervanwijk.nl)

Both domains are built from this same repository. Pages that exist in both languages share the same path, so the language switcher simply swaps the domain.

## Writing

Posts are Markdown files in `content/posts/`. A post in two languages is two files with the same slug: `my-post.en.md` and `my-post.nl.md`. Push to git and Dokploy builds and deploys both sites.
