# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial release with setup and teardown functionality
- `make setup` command to create local HTTPS domains
- `make teardown` command to remove local domains
- `make status` command to show configured domains
- `make install-mkcert` command for manual mkcert installation
- Automatic SSL certificate generation using mkcert
- Apache virtual host configuration
- Interactive prompts for domain setup
- Custom project directory and certificate path options
- Basic index.html template for new projects

### Changed
- N/A

### Deprecated
- N/A

### Removed
- N/A

### Fixed
- N/A

### Security
- N/A

---

## Version History

### 1.0.0 - 2026-03-11

#### Added
- Initial release with full local domain automation
- Setup script (`setup-local-domain.sh`) for creating HTTPS domains
- Teardown script (`teardown-local-domain.sh`) for removing domains
- Makefile wrapper for easy command execution
- README.md documentation
- CONTRIBUTING.md guidelines
- MIT License

---

## Notes

- **Date format**: YYYY-MM-DD
- **Version format**: MAJOR.MINOR.PATCH (SemVer)
- **Categories**: Added, Changed, Deprecated, Removed, Fixed, Security