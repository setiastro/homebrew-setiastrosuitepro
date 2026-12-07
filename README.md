```markdown
# homebrew-setiastrosuitepro

Official Homebrew tap for [SetiAstro Suite Pro](https://setiastro.com) — an advanced astrophotography toolkit for image calibration, stacking, registration, photometry, and visualization.

## Installation

First, add the tap and trust it. Recent versions of Homebrew only load casks and formulae from third-party taps you have trusted:

```bash
brew tap setiastro/setiastrosuitepro
brew trust setiastro/setiastrosuitepro
```

### Added the tap before December 2026?

This tap's history was cleaned up in December 2026 to remove old source archives, shrinking it from about 6 GB to under 1 MB. If you added the tap before then, `brew update` shows errors for it. Re-add the tap once to fix that and free the disk space. This does not uninstall SASpro:

```bash
rm -rf "$(brew --repository setiastro/setiastrosuitepro)"
brew tap setiastro/setiastrosuitepro
brew trust setiastro/setiastrosuitepro
```

### Cask (Recommended)

Installs the pre-built signed and notarized DMG. Works on macOS 12 Monterey and later. Homebrew automatically selects the correct build for your Mac (Apple Silicon or Intel).

```bash
brew install --cask saspro
```

To update:
```bash
brew upgrade --cask saspro
```

To uninstall:
```bash
brew uninstall --cask saspro
```

### Formula (Build from Source)

For developers and power users. Builds SASpro from the tagged GitHub release source into its own Python 3.14 virtual environment inside Homebrew's folders, with dependencies from PyPI. It does not change any other Python installation or its packages.

```bash
brew install --formula saspro
```

To launch after formula install:
```bash
setiastrosuitepro
```

To update:
```bash
brew upgrade --formula saspro
```
Upgrades rebuild the environment, but dependencies that did not change are reused from pip's cache instead of being downloaded again.

To uninstall:
```bash
brew uninstall --formula saspro
```

## Requirements

### Cask
- macOS 12 Monterey or later
- Apple Silicon or Intel Mac

### Formula
- macOS 14 Sonoma or later (on Python 3.14, onnxruntime has no builds for older macOS)
- Apple Silicon (several dependencies no longer publish Intel builds; Intel Macs should use the cask)
- Homebrew Python 3.14 (`python@3.14`) — installed automatically as a dependency
- OpenMP (`libomp`) — installed automatically as a dependency

## Notes

### imagecodecs Warning
During formula installation you may see a warning about `imagecodecs/.dylibs/libgif.7.2.0.dylib`. This is a known cosmetic issue with how Homebrew tries to rewrite bundled library paths inside Python wheels. It does not affect runtime functionality — SASpro launches and runs correctly despite this warning.

### Command Line Tools Warning
On macOS 15 Sequoia you may see a warning about Command Line Tools for Xcode 26.3. This is a Homebrew display issue related to Apple's version numbering change (Xcode 26 = the Xcode release for macOS 15). The formula handles this automatically and installation will complete successfully.

### Python Version and Your Other Python Installations
The formula always builds SASpro on Homebrew's `python@3.14`, regardless of which other Python versions are installed, and keeps all of SASpro's packages in its own virtual environment. Python 3.12 still receives security fixes but no longer gets bug fixes, and the scientific Python packages SASpro depends on are dropping support for it, so the formula uses 3.14.

If installing `python@3.14` changed which Python `python3` runs in your shell, you can undo that without affecting SASpro:
```bash
brew unlink python@3.14
```

### Numba Threading
The formula automatically configures Numba to use the OpenMP threading layer (`NUMBA_THREADING_LAYER=omp`) and Homebrew's `libomp`, which lets SASpro run its parallel image processing (for example in the Blink Comparator) from multiple threads at once. This is handled transparently — no user configuration is needed. Settings you already have in your environment take precedence.

## Cask vs Formula — Which Should I Use?

| | Cask | Formula |
|---|---|---|
| Install type | Pre-built DMG | Built from release source (Python 3.14) |
| Install time | Fast (~400MB download) | Slower (~1.6GB with all deps) |
| Launches as | macOS .app in /Applications | Terminal command |
| Best for | Most users | Developers / power users |
| macOS requirement | 12+ | 14+ |
| Mac | Apple Silicon or Intel | Apple Silicon |

## Links

- [SetiAstro Suite Pro Website](https://setiastro.com)
- [GitHub Repository](https://github.com/setiastro/setiastrosuitepro)
- [Releases](https://github.com/setiastro/setiastrosuitepro/releases)
- [PyPI Package](https://pypi.org/project/setiastrosuitepro)
- [Discord Community](https://discord.gg/pJEUgdmwvY)

## Issues

If you encounter issues with the Homebrew tap itself (cask or formula definitions), please open an issue in this repository:  
[https://github.com/setiastro/homebrew-setiastrosuitepro/issues](https://github.com/setiastro/homebrew-setiastrosuitepro/issues)

For issues with SASpro itself, please use the main repository:  
[https://github.com/setiastro/setiastrosuitepro/issues](https://github.com/setiastro/setiastrosuitepro/issues)

## Credits

Formula and cask maintained by [Franklin Marek](https://setiastro.com).  
Special thanks to Tim (BinaryAstro_Tim) for his contributions to solving the Numba OpenMP threading configuration for the formula install.
```
