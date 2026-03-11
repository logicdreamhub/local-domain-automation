# Local Domain Setup Automation
# ==============================
# Automates the creation of local HTTPS domains using mkcert and Apache

.PHONY: setup teardown install-mkcert status help

# Default target
help:
	@echo "Local Domain Setup - Available Commands:"
	@echo "========================================="
	@echo "  make setup          - Create a new local domain with HTTPS"
	@echo "  make teardown       - Remove an existing local domain"
	@echo "  make install-mkcert - Install mkcert (if not already installed)"
	@echo "  make status         - Show configured local domains"
	@echo "  make help           - Show this help message"

# Install mkcert automatically
install-mkcert:
	@echo "Installing mkcert..."
	@./scripts/setup-local-domain.sh --install-mkcert

# Setup new local domain
setup:
	@./scripts/setup-local-domain.sh

# Teardown/remove local domain
teardown:
	@./scripts/teardown-local-domain.sh

# Show status of configured domains
status:
	@echo "Configured Local Domains:"
	@echo "========================="
	@grep "\.local$$" /etc/hosts 2>/dev/null || echo "No local domains configured"
	@echo ""
	@echo "Apache Sites:"
	@ls /etc/apache2/sites-enabled/*.local.conf 2>/dev/null | xargs -n1 basename 2>/dev/null || echo "No local sites enabled"