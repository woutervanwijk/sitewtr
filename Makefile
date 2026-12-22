HUGO ?= hugo
CONFIG_EN := config/_default/hugo.toml,config/en/hugo.toml
CONFIG_NL := config/_default/hugo.toml,config/nl/hugo.toml

.PHONY: build build-en build-nl serve-en serve-nl

build: build-en build-nl

build-en:
	$(HUGO) -e production --config "$(CONFIG_EN)" -d public-en --minify

build-nl:
	$(HUGO) -e production --config "$(CONFIG_NL)" -d public-nl --minify

# -D includes draft posts while previewing locally
serve-en:
	$(HUGO) server -e production --config "$(CONFIG_EN)" -D

serve-nl:
	$(HUGO) server -e production --config "$(CONFIG_NL)" -D
