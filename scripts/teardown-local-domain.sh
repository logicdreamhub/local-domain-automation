#!/bin/bash
#
# Local Domain Teardown Script
# =============================
# Safely removes a local domain setup including hosts entry,
# Apache virtual host, SSL certificates, and optionally project files
#
# Usage: ./scripts/teardown-local-domain.sh [domain]
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

# Check if running as root
check_not_root() {
    if [[ $EUID -eq 0 ]]; then
        log_error "This script should not be run as root"
        exit 1
    fi
}

# Get current username
get_username() {
    echo "$(whoami)"
}

# Get certificate directory (default)
get_cert_dir() {
    echo "$HOME/certs"
}

# Get default project directory
get_default_project_dir() {
    local domain="$1"
    echo "/var/www/${domain}"
}

# List configured local domains
list_configured_domains() {
    echo ""
    log_info "Configured local domains:"
    echo ""
    
    if grep -q "\.local$" /etc/hosts 2>/dev/null; then
        grep "\.local$" /etc/hosts | awk '{print $4}'
    else
        echo "  No local domains found in /etc/hosts"
    fi
    
    echo ""
    log_info "Enabled Apache local sites:"
    echo ""
    
    if ls /etc/apache2/sites-enabled/*.local.conf 2>/dev/null > /dev/null; then
        ls /etc/apache2/sites-enabled/*.local.conf 2>/dev/null | xargs -n1 basename | sed 's/.conf$//'
    else
        echo "  No local sites enabled"
    fi
    
    echo ""
}

# Remove domain from /etc/hosts
remove_from_hosts() {
    local domain="$1"
    
    log_info "Removing $domain from /etc/hosts..."
    
    # Check if domain exists in hosts
    if ! grep -q "127.0.0.1.*${domain}" /etc/hosts 2>/dev/null; then
        log_warn "$domain not found in /etc/hosts, skipping..."
        return 0
    fi
    
    # Create backup
    sudo cp /etc/hosts /etc/hosts.backup.$(date +%Y%m%d%H%M%S)
    
    # Remove the line
    sudo grep -v "127.0.0.1.*${domain}" /etc/hosts > /tmp/hosts.tmp
    sudo mv /tmp/hosts.tmp /etc/hosts
    
    log_success "$domain removed from /etc/hosts"
}

# Disable Apache virtual host
disable_apache_site() {
    local domain="$1"
    
    local config_file="/etc/apache2/sites-available/${domain}.conf"
    
    log_info "Disabling Apache site: $domain..."
    
    # Check if site is enabled
    if [ -L "/etc/apache2/sites-enabled/${domain}.conf" ]; then
        sudo a2dissite "${domain}.conf"
        log_success "Site disabled: $domain"
    else
        log_warn "Site $domain is not enabled, skipping..."
    fi
    
    # Ask if user wants to remove config file
    if [ -f "$config_file" ]; then
        read -p "Do you want to remove the config file? [y/N]: " remove_config
        if [[ "$remove_config" == "y" || "$remove_config" == "Y" ]]; then
            sudo rm -f "$config_file"
            log_success "Config file removed: $config_file"
        fi
    fi
}

# Remove SSL certificates
remove_certificates() {
    local domain="$1"
    local cert_dir="$2"
    
    log_info "Removing SSL certificates for $domain..."
    
    local cert_files=("${cert_dir}/${domain}.crt" "${cert_dir}/${domain}-key.pem" "${cert_dir}/${domain}.pem")
    
    local found_any=false
    for cert_file in "${cert_files[@]}"; do
        if [ -f "$cert_file" ]; then
            found_any=true
            break
        fi
    done
    
    if [ "$found_any" = false ]; then
        log_warn "No certificates found for $domain, skipping..."
        return 0
    fi
    
    # Remove certificate files
    for cert_file in "${cert_files[@]}"; do
        if [ -f "$cert_file" ]; then
            rm -f "$cert_file"
            log_info "Removed: $cert_file"
        fi
    done
    
    # Check if certs directory is empty, offer to remove
    if [ -d "$cert_dir" ]; then
        local cert_count=$(ls -A "$cert_dir" 2>/dev/null | wc -l)
        if [ "$cert_count" -eq 0 ]; then
            read -p "Certificate directory is empty. Remove it? [y/N]: " remove_dir
            if [[ "$remove_dir" == "y" || "$remove_dir" == "Y" ]]; then
                rmdir "$cert_dir" 2>/dev/null && log_success "Removed empty cert directory: $cert_dir"
            fi
        fi
    fi
    
    log_success "Certificates removed for $domain"
}

# Remove project directory (optional)
remove_project_dir() {
    local project_dir="$1"
    
    log_info "Checking project directory: $project_dir..."
    
    if [ ! -d "$project_dir" ]; then
        log_warn "Project directory does not exist, skipping..."
        return 0
    fi
    
    # Ask user if they want to delete the project directory
    echo ""
    log_warn "Project directory contains your application files!"
    echo "  Path: $project_dir"
    echo ""
    read -p "Do you want to DELETE the project directory and all its contents? [y/N]: " delete_project
    if [[ "$delete_project" == "y" || "$delete_project" == "Y" ]]; then
        log_info "Removing project directory..."
        sudo rm -rf "$project_dir"
        log_success "Project directory deleted: $project_dir"
    else
        log_info "Keeping project directory: $project_dir"
    fi
}

# Reload Apache
reload_apache() {
    log_info "Testing Apache configuration..."
    
    # Test configuration
    if sudo apache2ctl configtest 2>&1 | grep -q "Syntax OK"; then
        log_info "Reloading Apache..."
        sudo systemctl reload apache2
        log_success "Apache reloaded successfully!"
    else
        log_error "Apache configuration test failed!"
        log_warn "Manual intervention may be required"
        return 1
    fi
}

# Main teardown function
main_teardown() {
    local domain="$1"
    
    echo ""
    echo "========================================"
    echo "  Local Domain Teardown"
    echo "========================================"
    echo ""
    
    check_not_root
    
    # If no domain provided, list available and prompt
    if [ -z "$domain" ]; then
        list_configured_domains
        
        read -p "Enter the local domain to remove: " domain
        
        if [ -z "$domain" ]; then
            log_error "Domain name cannot be empty"
            exit 1
        fi
    fi
    
    echo ""
    echo "--- Teardown Configuration ---"
    echo ""
    echo "Domain: $domain"
    echo ""
    
    # Get paths
    cert_dir=$(get_cert_dir)
    project_dir=$(get_default_project_dir "$domain")
    
    echo "Certificate directory: $cert_dir"
    echo "Project directory: $project_dir"
    echo ""
    
    # Confirm before proceeding
    read -p "Proceed with teardown? This will remove the domain configuration. [y/N]: " confirm
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        log_info "Teardown cancelled"
        exit 0
    fi
    
    echo ""
    echo "--- Starting Teardown ---"
    echo ""
    
    # Execute teardown steps
    remove_from_hosts "$domain"
    disable_apache_site "$domain"
    remove_certificates "$domain" "$cert_dir"
    remove_project_dir "$project_dir"
    reload_apache
    
    echo ""
    echo "========================================"
    echo "  Teardown Complete!"
    echo "========================================"
    echo ""
    log_success "Domain $domain has been removed"
    echo ""
    echo "Note: Your project files were kept unless you chose to delete them."
    echo ""
}

# Show help
show_help() {
    echo "Local Domain Teardown Script"
    echo ""
    echo "Usage: $0 [domain]"
    echo ""
    echo "If no domain is provided, you will be prompted to enter one."
    echo ""
    echo "Options:"
    echo "  --help, -h    Show this help message"
    echo ""
}

# Parse arguments
case "$1" in
    --help|-h)
        show_help
        exit 0
        ;;
    *)
        main_teardown "$1"
        ;;
esac