---
title: "Hallo, Hugo"
date: 2026-12-21
slug: "hello-hugo"
tags: ["meta", "hugo"]
description: "Waarom deze site nu met Hugo is gebouwd, en hoe de twee talen werken."
---

Deze site is nu gebouwd met [Hugo](https://gohugo.io), een statische sitegenerator. Geen database, geen server-side code: elke pagina is een gewoon HTML-bestand, opgebouwd vanuit Markdown.

<!--more-->

## Twee domeinen, één repo

- Engels op [wouter.info](https://wouter.info)
- Nederlands op [woutervanwijk.nl](https://woutervanwijk.nl)

Beide domeinen worden gebouwd vanuit dezezelfde repository. Pagina's die in beide talen bestaan, delen hetzelfde pad, dus de taalwisselaar wisselt simpelweg van domein.

## Schrijven

Berichten zijn Markdown-bestanden in `content/posts/`. Een bericht in twee talen bestaat uit twee bestanden met dezelfde slug: `my-post.en.md` en `my-post.nl.md`. Push naar git en Dokploy bouwt en deployt beide sites.
