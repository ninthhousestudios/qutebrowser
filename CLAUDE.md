# CLAUDE.md - qutebrowser

## Project Overview

qutebrowser is a keyboard-focused browser with a minimal GUI, built on Python and Qt (PyQt5/PyQt6). It uses QtWebEngine (Chromium-based) as its rendering backend.

## Development Setup

```bash
# Create virtualenv and install deps
tox -e mkvenv

# Run from source
python -m qutebrowser --debug --temp-basedir
```

## Running Tests

```bash
# Full test suite via tox
tox

# Specific test file
python -m pytest tests/unit/browser/test_history.py

# Linting
tox -e flake8,pylint,mypy-pyqt6
```

## Key Directories

- `qutebrowser/browser/` - Core browser logic (tabs, commands, schemes)
- `qutebrowser/config/` - Configuration system; settings defined in `configdata.yml`
- `qutebrowser/mainwindow/` - Main window, tab bar, statusbar
- `qutebrowser/misc/` - Sessions, utilities
- `qutebrowser/components/` - Commands and components
- `qutebrowser/html/` - Jinja2 templates for internal pages (qute:// scheme)
- `tests/unit/`, `tests/end2end/` - Test suites

## Coding Conventions

- Python 3.10+, supports both Qt 5.15+ and Qt 6.2+
- Linted with flake8, pylint, mypy, vulture
- Max cyclomatic complexity: 12
- Config values accessed via `config.val.<setting_name>`
- Commands registered with `@cmdutils.register()` decorators
- Internal pages use `qute://` scheme with handlers in `qutescheme.py` and Jinja2 templates in `html/`
- Qt imports use the compatibility layer: `from qutebrowser.qt.core import ...`

## Adding a New Config Setting

1. Add entry to `qutebrowser/config/configdata.yml` (alphabetical within section)
2. Access in code via `config.val.section.setting_name`

## Adding a New Command

1. Define method in `qutebrowser/browser/commands.py` (for tab/window commands)
2. Decorate with `@cmdutils.register(instance='command-dispatcher', scope='window', name='command-name')`
3. Default keybindings go in `bindings.default` section of `configdata.yml`

## Adding a New Internal Page (qute:// scheme)

1. Add handler function in `qutebrowser/browser/qutescheme.py` with `@add_handler('name')`
2. Create Jinja2 template in `qutebrowser/html/name.html` extending `base.html`
