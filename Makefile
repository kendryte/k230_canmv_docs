# Minimal Makefile for Sphinx documentation with multi-language and multi-version support

### Configurable Variables (override via command line or environment)
SPHINXOPTS          ?=
SPHINXBUILD         ?= sphinx-build
SPHINXMULTIVERSION  ?= sphinx-multiversion
# Set this to a reachable template/static asset server when building the site.
WEB_DOCS_BUILDER_URL ?=

### Directory Structure
BUILDDIR            = _build
CONFDIR             = .
SOURCEDIR_EN        = en
SOURCEDIR_ZH        = zh


### Internal Variables
MKDIR_P = mkdir -p
WGET = wget

### Template and Static Files
WEB_FILES = \
    _static/init_mermaid.js \
    _static/mermaid.min.js \
    _static/transform.js \
    _static/topbar.css \
    _static/auto-nums.css \
    _static/custom-theme.css \
    _static/kdocs-ai-assistant.js \
    _static/kdocs-ai-assistant.css \
    _static/img/ai/AI.gif \
    _static/img/ai/AI-still.png \
    _templates/versionsFlex.html \
    _templates/layout.html \
    _templates/Fleft.html \
    _templates/Footer.html \
    _templates/Fright.html \
    _templates/FleftEn.html \
    _templates/FooterEn.html \
    _templates/FrightEn.html \
    _templates/logo.html \
    _templates/login.html \
    _templates/loginEn.html \
    _templates/lang.html \
    _templates/navEn.html \
    _templates/nav.html \
    _templates/content.html \
	_templates/contentEn.html 

TEMPLATE_ZH = \
    _static/init_mermaid.js \
    _static/mermaid.min.js \
    _static/transform.js \
    _static/kdocs-ai-assistant.js \
    _static/kdocs-ai-assistant.css \
    _static/img/ai/AI.gif \
    _static/img/ai/AI-still.png \
    _templates/versionsFlex.html \
    _templates/Fleft.html \
    _templates/Footer.html \
    _templates/Fright.html \
    _templates/layout.html \
    _templates/logo.html \
    _templates/login.html \
    _templates/lang.html \
    _templates/nav.html \
    _templates/content.html \
    _static/topbar.css \
    _static/custom-theme.css \
    _static/auto-nums.css

TEMPLATE_EN = \
    _static/init_mermaid.js \
    _static/mermaid.min.js \
    _static/transform.js \
    _static/kdocs-ai-assistant.js \
    _static/kdocs-ai-assistant.css \
    _static/img/ai/AI.gif \
    _static/img/ai/AI-still.png \
    _templates/versionsFlex.html \
    _templates/FleftEn.html \
    _templates/FooterEn.html \
    _templates/FrightEn.html \
    _templates/layout.html \
    _static/topbar.css \
    _static/custom-theme.css \
    _templates/logo.html \
    _static/auto-nums.css \
    _templates/loginEn.html \
    _templates/lang.html \
    _templates/navEn.html \
    _templates/contentEn.html \





# Default target - show help message
help:
	@echo "Please use \`make <target>' where <target> is one of:"
	@echo "  html          Build single-version HTML for both languages"
	@echo "  html-en       Build English single-version HTML"
	@echo "  html-zh       Build Chinese single-version HTML"
	@echo "  mhtml         Build multi-version HTML for both languages"
	@echo "  mhtml-en      Build English multi-version HTML"
	@echo "  mhtml-zh      Build Chinese multi-version HTML"
	@echo "  clean         Remove build output"
	@echo "  clean-templates Remove downloaded templates and static files"

# Combined HTML build targets
html: $(WEB_FILES) html-en html-zh

html-en: 
	@SPHINX_LANGUAGE=en $(SPHINXBUILD) -b html "$(SOURCEDIR_EN)" "$(BUILDDIR)/html/en" -c "$(CONFDIR)"

html-zh: 
	@SPHINX_LANGUAGE=zh_CN $(SPHINXBUILD) -b html "$(SOURCEDIR_ZH)" "$(BUILDDIR)/html/zh" -c "$(CONFDIR)"

# Multi-version HTML targets
mhtml: $(WEB_FILES) mhtml-en mhtml-zh

# Fix git safe.directory issue in Docker container
git-config:
	@git config --global --add safe.directory "*"

mhtml-en: git-config $(TEMPLATE_EN)
	@SPHINX_LANGUAGE=en $(SPHINXMULTIVERSION) "$(SOURCEDIR_EN)" "$(BUILDDIR)/en" $(SPHINXOPTS) -c "$(CONFDIR)"

mhtml-zh: git-config $(TEMPLATE_ZH)
	@SPHINX_LANGUAGE=zh_CN $(SPHINXMULTIVERSION) "$(SOURCEDIR_ZH)" "$(BUILDDIR)/zh" $(SPHINXOPTS) -c "$(CONFDIR)"

# File download infrastructure
_static _templates:
	@$(MKDIR_P) $@

$(WEB_FILES): | _static _templates
	@$(MKDIR_P) "$(dir $@)"
	@if [ ! -f "$@" ]; then \
		test -n "$(WEB_DOCS_BUILDER_URL)" || { echo "Set WEB_DOCS_BUILDER_URL to your template server"; exit 1; }; \
		$(WGET) $(WEB_DOCS_BUILDER_URL)/$@ -O $@; \
	fi

# Cleanup targets
clean:
	@rm -rf "$(BUILDDIR)"

clean-templates:
	@rm -rf _static _templates

.DELETE_ON_ERROR:
.SILENT: _static _templates clean clean-templates
.PHONY: help html html-all html-en html-zh mhtml mhtml-en mhtml-zh clean clean-templates git-config
