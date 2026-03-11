# Contributing to Local Domain Automation

Thank you for your interest in contributing to Local Domain Automation! This document provides guidelines and instructions for contributing.

## How to Contribute

### Reporting Bugs

1. **Check existing issues** - Search the issue tracker to see if the bug has already been reported.
2. **Create a new issue** - If not found, create a new issue with:
   - A clear, descriptive title
   - Steps to reproduce the issue
   - Expected vs actual behavior
   - System information (OS, Apache version, bash version)
   - Any relevant log output or error messages

### Suggesting Features

1. **Check existing issues** - Search for existing feature requests.
2. **Create a feature request** - Include:
   - A clear description of the feature
   - The problem it solves
   - Any alternative solutions you've considered
   - Examples of how it would work

### Pull Requests

1. **Fork the repository** - Create your own fork.
2. **Create a branch** - Use a descriptive branch name:
   - `feature/your-feature-name` for new features
   - `fix/bug-description` for bug fixes
   - `docs/description` for documentation changes
3. **Make your changes** - Follow the coding standards below.
4. **Test your changes** - Ensure all functionality works as expected.
5. **Submit a pull request** - Include a clear description of your changes.

## Coding Standards

### Shell Scripts

- Use `#!/bin/bash` shebang
- Use `set -e` for error handling
- Use functions for reusable code blocks
- Quote all variables: `"$var"` not `$var`
- Use `[[ ]]` for conditionals
- Use `local` for function variables
- Include comments for complex logic
- Follow [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)

### Makefile

- Use `.PHONY` for non-file targets
- Keep commands simple and composable
- Use `@` prefix to silence commands where appropriate

## Testing

Before submitting a PR, test your changes:

1. **Functional testing** - Run the scripts in a test environment
2. **Syntax checking** - Run `shellcheck` on shell scripts:
   ```bash
   shellcheck scripts/*.sh
   ```
3. **Makefile validation** - Run `make -n` to dry-run and check syntax

## Code Review Process

1. Ensure your code passes all checks above
2. Be responsive to reviewer feedback
3. Keep commits atomic and well-described

## Questions?

Feel free to open an issue with the "question" label if you have any questions about contributing.

## License

By contributing, you agree that your contributions will be licensed under the MIT License.