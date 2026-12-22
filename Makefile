# Makefile for dotfiles management
# Run 'make help' for usage information

.PHONY: help install clean asdf asdf-clean claude codex vibe gemini paseo ollama

# Default target
.DEFAULT_GOAL := help

# Colors for output
YELLOW := \033[1;33m
GREEN := \033[0;32m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "Dotfiles Makefile"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-15s$(NC) %s\n", $$1, $$2}'

install: ## Install dotfiles (run install.sh)
	@echo "$(YELLOW)Installing dotfiles...$(NC)"
	@./install.sh

clean: ## Remove all dotfile symlinks
	@echo "$(YELLOW)Cleaning dotfiles...$(NC)"
	@./cleanup.sh

asdf: ## Setup asdf plugins and tools
	@echo "$(YELLOW)Setting up asdf...$(NC)"
	@./asdf/setup.sh

asdf-clean: ## Remove all unused asdf plugin installations
	@echo "$(YELLOW)Cleaning up asdf installations...$(NC)"
	@./asdf/cleanup.sh

claude: ## Set up Claude Code: symlink + plugins (globally disabled)
	@echo "$(YELLOW)Setting up Claude Code...$(NC)"
	@./claude/setup.sh

codex: ## Set up Codex: symlink + config seed
	@echo "$(YELLOW)Setting up Codex...$(NC)"
	@./codex/setup.sh

vibe: ## Set up Mistral Vibe: symlink + config seed
	@echo "$(YELLOW)Setting up Mistral Vibe...$(NC)"
	@./vibe/setup.sh

gemini: ## Set up Gemini: symlink + settings seed
	@echo "$(YELLOW)Setting up Gemini...$(NC)"
	@./gemini/setup.sh

paseo: ## Set up Paseo: settings + plugins
	@echo "$(YELLOW)Setting up Paseo...$(NC)"
	@./paseo/setup.sh

ollama: ## Set up Ollama: LaunchAgent + models
	@echo "$(YELLOW)Setting up Ollama...$(NC)"
	@./ollama/setup.sh
