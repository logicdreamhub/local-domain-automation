#!/bin/bash
#
# Local Domain Setup Script
# =========================
# Automates the creation of local HTTPS domains using mkcert and Apache
#
# Usage: ./scripts/setup-local-domain.sh [--install-mkcert]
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

# Check if mkcert is installed
check_mkcert() {
    if command -v mkcert &> /dev/null; then
        return 0
    else
        return 1
    fi
}

# Install mkcert
install_mkcert() {
    log_info "Installing mkcert..."
    
    # Check if apt is available
    if command -v apt &> /dev/null; then
        log_info "Updating package lists..."
        sudo apt update -qq
        
        log_info "Installing libnss3-tools (required for mkcert)..."
        sudo apt install -y -qq libnss3-tools
        
        log_info "Downloading and installing mkcert..."
        curl -sSfL 'https://mkcert.art/download/v1.4.4/mkcert-linux-amd64' \
            -o /tmp/mkcert \
            && chmod +x /tmp/mkcert \
            && sudo mv /tmp/mkcert /usr/local/bin/mkcert
        
        log_info "Creating local CA..."
        mkcert -install
        
        log_success "mkcert installed successfully!"
    else
        log_error "apt not found. Please install mkcert manually."
        exit 1
    fi
}

# Check if Apache2 is installed
check_apache() {
    if command -v apache2ctl &> /dev/null; then
        return 0
    else
        log_error "Apache2 is not installed. Please install it first:"
        echo "  sudo apt install apache2"
        exit 1
    fi
}

# Check if Apache SSL module is enabled
check_ssl_module() {
    if [ -f /etc/apache2/mods-enabled/ssl.load ]; then
        return 0
    else
        log_info "Enabling SSL module..."
        sudo a2enmod ssl
        return 1
    fi
}

# Get current username
get_username() {
    echo "$(whoami)"
}

# Get home directory
get_home_dir() {
    echo "$HOME"
}

# Add domain to /etc/hosts
add_to_hosts() {
    local domain="$1"
    
    log_info "Adding $domain to /etc/hosts..."
    
    # Check if domain already exists in hosts
    if grep -q "127.0.0.1.*${domain}" /etc/hosts 2>/dev/null; then
        log_warn "$domain already exists in /etc/hosts, skipping..."
        return 0
    fi
    
    # Create backup of hosts file
    sudo cp /etc/hosts /etc/hosts.backup.$(date +%Y%m%d%H%M%S)
    
    # Add domain to hosts
    echo "127.0.0.1   ${domain}" | sudo tee -a /etc/hosts > /dev/null
    
    log_success "$domain added to /etc/hosts"
}

# Generate SSL certificates
generate_certificates() {
    local domain="$1"
    local cert_dir="$2"
    
    log_info "Generating SSL certificates for $domain..."
    
    # Create certs directory if it doesn't exist
    mkdir -p "$cert_dir"
    
    # Change to certs directory
    pushd "$cert_dir" > /dev/null
    
    # Generate certificates
    mkcert "${domain}"
    
    # Rename the generated files to have consistent names
    if [ -f "${domain}.pem" ]; then
        mv "${domain}.pem" "${domain}.crt" 2>/dev/null || true
    fi
    
    popd > /dev/null
    
    log_success "Certificates generated in $cert_dir"
}

# Create project directory
create_project_dir() {
    local project_dir="$1"
    
    log_info "Creating project directory: $project_dir..."
    
    # Create directory if it doesn't exist
    if [ ! -d "$project_dir" ]; then
        sudo mkdir -p "$project_dir"
        sudo chown -R "$(whoami):$(whoami)" "$project_dir"
        log_success "Created $project_dir"
    else
        log_warn "$project_dir already exists, skipping..."
    fi
}

# Create basic index.html if directory is empty
create_index_html() {
    local project_dir="$1"
    local domain="$2"
    
    # Check if directory is empty (no HTML files)
    if [ ! "$(ls -A "$project_dir" 2>/dev/null | grep -E '\.(html|htm)$')" ]; then
        log_info "Creating basic index.html..."
        
        cat > "$project_dir/index.html" << 'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Local Development Server</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
            max-width: 800px;
            margin: 50px auto;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            color: #333;
        }
        .container {
            background: white;
            border-radius: 10px;
            padding: 40px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
        }
        h1 {
            color: #667eea;
            margin-bottom: 10px;
        }
        .status {
            display: inline-block;
            background: #d4edda;
            color: #155724;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 14px;
            margin-bottom: 20px;
        }
        .info {
            background: #f8f9fa;
            border-left: 4px solid #667eea;
            padding: 15px 20px;
            margin: 20px 0;
        }
        code {
            background: #f4f4f4;
            padding: 2px 8px;
            border-radius: 3px;
            font-family: 'Courier New', monospace;
        }
        .commands {
            background: #2d2d2d;
            color: #f8f8f2;
            padding: 20px;
            border-radius: 5px;
            overflow-x: auto;
            margin: 20px 0;
        }
        .commands code {
            background: none;
            color: #f8f8f2;
            padding: 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎉 Local Development Server</h1>
        <span class="status">✓ HTTPS Enabled</span>
        
        <div class="info">
            <p>Your local domain <strong><code id="domain"></code></strong> is now running over HTTPS!</p>
        </div>
        
        <h3>Quick Start Commands:</h3>
        <div class="commands">
            <code># To set up a new local domain:
make setup

# To remove a local domain:
make teardown

# To see all configured domains:
make status</code>
        </div>
        
        <p>Place your project files in the project directory and they will be served here.</p>
    </div>
    
    <script>
        document.getElementById('domain').textContent = window.location.hostname;
    </script>
</body>
</html>
HTMLEOF
        
        log_success "Created index.html in $project_dir"
    else
        log_warn "Project directory already has HTML files, skipping index.html creation"
    fi
}

# Create Apache virtual host configuration
create_virtual_host() {
    local domain="$1"
    local project_dir="$2"
    local cert_dir="$3"
    local username="$4"
    
    local config_file="/etc/apache2/sites-available/${domain}.conf"
    
    log_info "Creating Apache Virtual Host configuration for $domain..."
    
    # Check if config already exists
    if [ -f "$config_file" ]; then
        log_warn "Virtual host config already exists for $domain, overwriting..."
    fi
    
    # Create the virtual host config
    cat > "/tmp/${domain}.conf" << VHOSTEOF
<VirtualHost *:443>
    ServerName ${domain}
    DocumentRoot ${project_dir}
    
    SSLEngine on
    SSLCertificateFile ${cert_dir}/${domain}.crt
    SSLCertificateKeyFile ${cert_dir}/${domain}-key.pem
    
    <Directory ${project_dir}>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog ${project_dir}/error.log
    CustomLog ${project_dir}/access.log combined
</VirtualHost>
VHOSTEOF
    
    # Copy to apache sites-available
    sudo mv "/tmp/${domain}.conf" "$config_file"
    
    log_success "Virtual host configuration created"
}

# Enable Apache site
enable_apache_site() {
    local domain="$1"
    
    log_info "Enabling Apache site: $domain..."
    
    # Enable the site
    sudo a2ensite "${domain}.conf"
    
    log_success "Site enabled: $domain"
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
        log_warn "Site may have been enabled but Apache needs manual fix"
        return 1
    fi
}

# Main setup function
main_setup() {
    echo ""
    echo "========================================"
    echo "  Local Domain Setup with HTTPS"
    echo "========================================"
    echo ""
    
    check_not_root
    
    # Check and install mkcert if needed
    if ! check_mkcert; then
        log_warn "mkcert is not installed"
        read -p "Do you want to install mkcert now? [Y/n]: " install_mkcert
        if [[ "$install_mkcert" != "n" && "$install_mkcert" != "N" ]]; then
            install_mkcert
        else
            log_error "Cannot proceed without mkcert"
            exit 1
        fi
    fi
    
    # Check Apache
    check_apache
    
    # Ensure SSL module is enabled
    check_ssl_module || true
    
    echo ""
    echo "--- Domain Configuration ---"
    echo ""
    
    # Get domain name from user
    read -p "Enter your local domain name (e.g., myagent.local): " domain
    
    if [ -z "$domain" ]; then
        log_error "Domain name cannot be empty"
        exit 1
    fi
    
    # Validate domain format (basic check)
    if [[ ! "$domain" =~ \.local$ ]]; then
        log_warn "Domain doesn't end with .local, this might cause issues"
        read -p "Continue anyway? [y/N]: " continue_anyway
        if [[ "$continue_anyway" != "y" && "$continue_anyway" != "Y" ]]; then
            exit 1
        fi
    fi
    
    # Get project directory
    default_project_dir="/var/www/${domain}"
    read -p "Enter project directory path [$default_project_dir]: " project_dir
    project_dir="${project_dir:-$default_project_dir}"
    
    # Get certificate directory
    default_cert_dir="$HOME/certs"
    read -p "Enter certificate directory path [$default_cert_dir]: " cert_dir
    cert_dir="${cert_dir:-$default_cert_dir}"
    
    echo ""
    echo "--- Starting Setup ---"
    echo ""
    
    # Get username
    username=$(get_username)
    
    # Execute setup steps
    add_to_hosts "$domain"
    generate_certificates "$domain" "$cert_dir"
    create_project_dir "$project_dir"
    create_index_html "$project_dir" "$domain"
    create_virtual_host "$domain" "$project_dir" "$cert_dir" "$username"
    enable_apache_site "$domain"
    reload_apache
    
    echo ""
    echo "========================================"
    echo "  Setup Complete!"
    echo "========================================"
    echo ""
    echo "Your local domain is now available at:"
    echo "  ${GREEN}https://${domain}${NC}"
    echo ""
    echo "Project directory: $project_dir"
    echo "Certificate directory: $cert_dir"
    echo ""
    echo "To remove this domain later, run: make teardown"
    echo ""
}

# Show help
show_help() {
    echo "Local Domain Setup Script"
    echo ""
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  --help, -h       Show this help message"
    echo "  --install-mkcert Install mkcert without running setup"
    echo ""
    echo "Interactive mode:"
    echo "  Run without arguments to start interactive setup"
    echo ""
}

# Parse arguments
case "$1" in
    --help|-h)
        show_help
        exit 0
        ;;
    --install-mkcert)
        check_not_root
        install_mkcert
        exit 0
        ;;
    *)
        main_setup
        ;;
esac
