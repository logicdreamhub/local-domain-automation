# Local Domain Automation

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Automates the creation of local HTTPS domains using mkcert and Apache. Perfect for local development environments that require HTTPS support.

## ✨ Features

- 🔒 **HTTPS Ready** - Generate locally trusted SSL certificates automatically
- 🚀 **One-Command Setup** - Create new local domains with a single `make setup` command
- 🧹 **Clean Teardown** - Remove domains cleanly with `make teardown`
- 🎯 **Interactive Prompts** - Guided setup with customizable paths
- 📦 **Auto-Template** - Basic index.html template for quick start
- 🔧 **Makefile Wrapper** - Simple, memorable commands

## Prerequisites

### Required Software

| Software | Minimum Version | Installation |
|----------|---------------|--------------|
| Apache2 | 2.4.x | `sudo apt install apache2` |
| Bash | 4.0+ | Pre-installed on most Linux systems |
| curl | Any | `sudo apt install curl` |
| sudo | - | Pre-installed on most systems |

### System Requirements

- **Operating System**: Linux (Debian/Ubuntu tested)
- **User**: Non-root user with sudo access
- **Disk Space**: ~50MB for certificates and tools

## Installation

No installation required. Clone the repository and run:

```bash
cd local-domain-automation
```

The scripts will automatically install mkcert if needed.

## Usage

### Quick Start

```bash
# Create a new local domain with HTTPS
make setup

# Follow the interactive prompts:
# 1. Enter domain name (e.g., myapp.local)
# 2. Confirm project directory
# 3. Confirm certificate directory
```

### Available Commands

| Command | Description |
|---------|-------------|
| `make setup` | Create a new local domain with HTTPS |
| `make teardown` | Remove an existing local domain |
| `make status` | Show all configured local domains |
| `make install-mkcert` | Install mkcert manually |
| `make help` | Display available commands |

### Examples

#### Create a Basic Domain

```bash
$ make setup
========================================
  Local Domain Setup with HTTPS
========================================

Enter your local domain name (e.g., myagent.local): myapp.local
Enter project directory path [/var/www/myapp.local]: 
Enter certificate directory path [/home/user/certs]: 

--- Starting Setup ---
[INFO] Adding myapp.local to /etc/hosts...
[SUCCESS] myapp.local added to /etc/hosts
[INFO] Generating SSL certificates for myapp.local...
[SUCCESS] Certificates generated in /home/user/certs
[INFO] Creating project directory: /var/www/myapp.local...
[SUCCESS] Created /var/www/myapp.local
[INFO] Creating basic index.html...
[SUCCESS] Created index.html in /var/www/myapp.local
[INFO] Creating Apache Virtual Host configuration for myapp.local...
[SUCCESS] Virtual host configuration created
[INFO] Enabling Apache site: myapp.local...
[SUCCESS] Site enabled: myapp.local
[SUCCESS] Apache reloaded successfully!

========================================
  Setup Complete!
========================================

Your local domain is now available at:
  https://myapp.local
```

#### Remove a Domain

```bash
$ make teardown
========================================
  Local Domain Teardown
========================================

Enter the local domain to remove: myapp.local

--- Teardown Configuration ---
Domain: myapp.local
Certificate directory: /home/user/certs
Project directory: /var/www/myapp.local

Proceed with teardown? This will remove the domain configuration. [y/N]: y

--- Starting Teardown ---
[INFO] Removing myapp.local from /etc/hosts...
[SUCCESS] myapp.local removed from /etc/hosts
[INFO] Disabling Apache site: myapp.local...
[SUCCESS] Site disabled: myapp.local
[SUCCESS] Domain myapp.local has been removed
```

#### View Status

```bash
$ make status
Configured Local Domains:
=========================
myapp.local
test.local

Apache Sites:
myapp.local.conf
test.local.conf
```

## Project Structure

```
local-domain-automation/
├── scripts/
│   ├── setup-local-domain.sh      # Main setup script
│   └── teardown-local-domain.sh   # Main teardown script
├── Makefile                       # Makefile wrapper
├── README.md                      # This file
├── CONTRIBUTING.md                # Contribution guidelines
├── CHANGELOG.md                   # Version history
└── LICENSE                        # MIT License
```

## How It Works

1. **mkcert** is used to generate locally trusted SSL certificates
   - Downloads and installs mkcert automatically
   - Creates a local Certificate Authority
   - Generates domain-specific certificates

2. **Apache2** serves as the web server with SSL enabled
   - Enables SSL module if not already enabled
   - Creates virtual host configuration
   - Reloads Apache to apply changes

3. **/etc/hosts** is updated to resolve the local domain to 127.0.0.1
   - Creates backup before modifying
   - Adds domain entry for local resolution

## Configuration Options

During setup, you can customize:

| Option | Default | Description |
|--------|---------|-------------|
| Domain Name | (prompted) | Your local domain (e.g., `myapp.local`) |
| Project Directory | `/var/www/<domain>` | Where your web files will be stored |
| Certificate Directory | `~/certs` | Where SSL certificates will be saved |

## Troubleshooting

### Common Issues

#### "Permission denied" errors

Ensure you have sudo access and the script is executable:

```bash
chmod +x scripts/*.sh
```

#### Apache fails to reload

Check Apache configuration syntax:

```bash
sudo apache2ctl configtest
```

If syntax errors are found, check the virtual host config:

```bash
cat /etc/apache2/sites-available/<your-domain>.conf
```

#### Certificate trust issues

Reinstall the mkcert CA:

```bash
mkcert -install
```

#### Domain not resolving

Verify /etc/hosts entry:

```bash
grep <your-domain> /etc/hosts
```

Flush DNS cache if needed:

```bash
sudo systemctl restart systemd-resolved
```

#### Port 443 already in use

Check what's using port 443:

```bash
sudo lsof -i :443
```

Stop conflicting services or reconfigure them.

### Log Locations

- Apache error log: `/var/log/apache2/error.log`
- Apache access log: `/var/log/apache2/access.log`
- Virtual host logs: `<project-dir>/error.log`, `<project-dir>/access.log`

### Getting Help

1. Run `make help` for available commands
2. Check the [Issues](https://github.com/yourusername/local-domain-automation/issues) page
3. Review [CONTRIBUTING.md](CONTRIBUTING.md) for support options

## Security Notes

- The scripts require sudo access for system-level changes
- SSL certificates are stored in `~/certs/` by default
- The mkcert CA is installed locally for trust
- Scripts refuse to run as root for safety
- Backup files are created before modifying system files

## Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on:

- Reporting bugs
- Suggesting features
- Submitting pull requests
- Coding standards

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [mkcert](https://github.com/FiloSottile/mkcert) - Simple local HTTPS certificates
- [Apache HTTP Server](https://httpd.apache.org/) - Web server software

## Version History

See [CHANGELOG.md](CHANGELOG.md) for version history and notable changes.