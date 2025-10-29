# Contributing to Google Drive Cloner

Thank you for your interest in contributing to Google Drive Cloner! This document provides guidelines and instructions for contributing.

## Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/yourusername/drive-cloner.git
   cd drive-cloner
   ```
3. **Set up development environment**:
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```

## Development Workflow

1. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes** following our coding standards

3. **Write tests** for your changes:
   - Unit tests in `tests/`
   - Ensure all tests pass: `pytest`
   - Aim for >80% code coverage

4. **Run linters**:
   ```bash
   # Format code (if using black)
   black app/ tests/
   
   # Check types (if using mypy)
   mypy app/
   ```

5. **Commit your changes**:
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```
   
   Use conventional commit messages:
   - `feat:` for new features
   - `fix:` for bug fixes
   - `docs:` for documentation
   - `test:` for tests
   - `refactor:` for refactoring
   - `chore:` for maintenance

6. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request** on GitHub

## Coding Standards

- Follow PEP 8 style guide
- Use type hints for function signatures
- Write docstrings for all public functions/classes
- Keep functions focused and small
- Use meaningful variable names
- Add comments for complex logic

## Testing

- Write tests for all new functionality
- Ensure existing tests pass
- Use pytest for testing
- Mock external API calls
- Test edge cases and error handling

## Documentation

- Update README.md if adding new features
- Add docstrings to new functions/classes
- Update API documentation if adding endpoints
- Include examples where helpful

## Questions?

Feel free to open an issue for:
- Bug reports
- Feature requests
- Questions about implementation
- Documentation improvements

## Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Focus on the code, not the person
- Help others learn and grow

Thank you for contributing! 🎉

