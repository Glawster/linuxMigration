# Additional Instructions for linuxMigration

## Project-Specific Information

This file contains project-specific details for the **linuxMigration** repository. For the universal development rules, see `agent-instructions.md`; for directory placement, see `documentation/repositoryLayout.md`.

Kohya dataset scripts and the RunPod bootstrap have moved to
`~/Source/kohyaRunpod`. They are no longer folders in this repo.

## Project Overview

**linuxMigration** contains scripts and tools for migrating and organizing a Linux home directory from Pop!_OS to Ubuntu. It includes recovery pipelines for photos/videos, system configuration management, and home directory organization.

### Key Features
- Home directory migration scripts (Bash)
- Photo/video recovery pipeline (Python)
- System configuration management
- Duplicate detection and filtering
- Black/corrupt image detection

## Technology Stack

- **Bash**: Shell scripts for system-level operations
- **Python**: 3.8+ for image/video processing
- **Libraries**: imagehash, Pillow, pathlib, argparse
- **Platform**: Ubuntu 22.04+, Pop!_OS (source)

## Repository Structure

```
linuxMigration/
├── .github/
│   ├── agent-instructions.md             # Universal guidelines (deployed by OMP)
│   └── additional-instructions.md        # Project-specific (this file)
├── README.md                             # Repository entry point and documentation index
├── documentation/                        # Repository-wide guides (OMP-managed: repositoryLayout.md, requirementsManagement.md, ...)
├── project/                              # Project records for the whole repository
│   ├── currentIncrement.md               # Transient status of the active increment
│   ├── roadmap.md                        # Sequencing and priorities
│   ├── requirements/                     # requirementsIndex.md, features/nnn-name.md, prompt/nnn-name.md
│   └── adr/                              # adrIndex.md, nnn-decisionName.md
├── linuxBootstrap/                       # Profile-driven Linux machine configuration (subproject)
│   ├── linuxBootstrapIndex.md            # linuxBootstrap guide and documentation index
│   ├── bootstrap.sh                      # Bootstrap CLI (install, update, status, profile, capture)
│   ├── migrateToRaid.sh                  # andy-pc → raid-pc storage migration (requirement 001)
│   ├── hardwareSnapshot.sh               # Hardware snapshot and temperature history
│   ├── pullRemote.sh, pullTvPcVideos.sh  # Remote rsync pulls
│   ├── lib/                              # Modules and standalone-script libraries
│   ├── profiles/                         # Role and host profiles (YAML)
│   ├── configs/                          # Managed files and templates (incl. migrateToRaid/config.json)
│   ├── documentation/                    # linuxBootstrap guides (incl. migrateToRaid.md)
│   └── tests/                            # Bash test suite (runTests.sh)
├── recoveryTools/                        # Photo/video recovery pipeline (subproject)
│   ├── recoveryPipeline.py               # Main recovery orchestration
│   ├── dedupeImages.py                   # Perceptual hash image deduplication
│   ├── dedupeVideos.py                   # Video deduplication
│   ├── filterBlackImages.py              # Black/corrupt image removal
│   ├── sortImagesByResolution.py         # Organize by resolution
│   ├── sortVideosByDuration.py           # Organize by duration
│   ├── buildImageTimeline.py             # Timeline organization
│   ├── cleanRecoveredFiles.py            # Post-recovery cleanup
│   ├── flattenRecovery.py                # Flatten directory structure
│   ├── recoveryCommon.py                 # Shared utilities
│   └── requirements.txt                  # Python dependencies
├── sidecarEditor/                        # EXIF metadata editor
├── organiseHome.sh                       # Main home directory migration
├── organiseOfficeFiles.sh                # Office document organization
├── organiseWindowsHome.sh                # Windows migration
├── pdfFiler.sh                           # PDF organization
├── installLinuxApps.sh                   # Application installer
├── setupBattlenetPrefix.sh               # Gaming setup
├── migrateToRaid                         # Launcher for linuxBootstrap/migrateToRaid.sh
├── branchVersion                         # Numbers branches and tags merged work (branchVersion.py)
├── hardwareSnapshot                      # Launcher for linuxBootstrap/hardwareSnapshot.sh
└── [other scripts]                       # Various utilities
```

## Bash Scripts

### organiseHome.sh - Main Migration Script

Primary script for organizing home directory structure.

> **Note:** For generic Bash scripting safety patterns and common functions, see [Bash Scripting](agent-instructions.md#bash-scripting) in the generic guidelines.

**Key Features:**
- Creates standard directory structure
- Moves files to appropriate locations
- Preserves original structure where needed
- Interactive confirmations for destructive operations
- Comprehensive logging

**Usage:**
```bash
# Run from home directory
cd ~
bash /path/to/organiseHome.sh

# Or with explicit paths
bash organiseHome.sh --source /old/home --target /new/home
```

**Directory Structure Created:**
```
~/
├── Documents/
│   ├── Work/
│   ├── Personal/
│   └── Archive/
├── Media/
│   ├── Photos/
│   ├── Videos/
│   └── Music/
├── Development/
│   ├── Projects/
│   └── Tools/
└── [other standard directories]
```

**Project-Specific Bash Patterns:**

The scripts in this repository follow the generic bash patterns documented in [Bash Scripting](agent-instructions.md#bash-scripting). Examples specific to organiseHome.sh:
```bash
echo "=== Starting Home Directory Organization ==="
echo "source: $sourceDir"
echo "target: $targetDir"

echo "...creating directory structure"
makeDir "$targetDir/Documents"
makeDir "$targetDir/Media"

echo "...moving files"
moveIfExists "$sourceDir/file.txt" "$targetDir/Documents"

echo "=== Organization Complete ==="
```

## Subprojects

This repository contains two major subprojects, each with its own focus and tooling:

1. **recoveryTools**: Photo/video recovery pipeline for PhotoRec output
2. **linuxBootstrap**: Profile-driven configuration of the Linux machines and
   storage migration to raid-pc

### linuxBootstrap - Machine Configuration and Storage Migration

- Entry points: `bootstrap.sh` (preview by default, `--confirm` to apply) and
  standalone tools `migrateToRaid.sh`, `hardwareSnapshot.sh`, `pullRemote.sh`,
  `pullTvPcVideos.sh`.
- Standalone tools source `organiseMyProjects` `logUtils.sh`; tests substitute
  it via `LOG_UTILS`.
- linuxMigration is one OMP-managed project rooted at the repository root.
  Requirements, ADRs, the roadmap and `currentIncrement.md` for every subproject,
  linuxBootstrap included, live in the root `project/` folder
  (`project/requirements/features/nnn-name.md`, `project/adr/nnn-name.md`). Do
  not create `project/` folders inside subprojects.
- Tests: `./tests/runTests.sh` (all) or `./tests/migrateToRaidTests.sh` (storage
  migration only). Tests use command doubles and temporary directories and must
  never touch real mounts, raid-pc or user data.
- `migrateToRaid` safety rules are recorded in
  `project/adr/001-raidMigrationSafety.md`; changes must keep
  copy → verify → record → explicit removal, and must never weaken the
  SAFE TO REMOVE checks.

### recoveryTools - Photo/Video Recovery Pipeline

> **Note:** For generic recovery pipeline patterns, see [Recovery Pipeline Pattern](agent-instructions.md#recovery-pipeline-pattern) in the generic guidelines.

All recoveryTools follow the standard in-place processing pattern: work in directory, move filtered items to subdirectories.

#### recoveryCommon.py - Shared Utilities

Shared constants and helper functions for the recovery pipeline.

**File Type Detection:**
```python
from recoveryCommon import isImage, isVideo, IMAGE_EXTS, VIDEO_EXTS

# Supported formats
IMAGE_EXTS = {".jpg", ".jpeg", ".png", ".tif", ".tiff", ".bmp", ".gif", ".webp", ".heic", ".cr2", ".nef"}
VIDEO_EXTS = {".mp4", ".mov", ".avi", ".mkv", ".mpg", ".mpeg", ".mts", ".m2ts", ".wmv", ".3gp"}

# Check file types
if isImage(filePath):
    # Handle image
    pass

if isVideo(filePath):
    # Handle video
    pass
```

**Path Utilities:**
```python
from recoveryCommon import isRelativeTo

# Python 3.8-compatible relative path checking
if isRelativeTo(filePath, parentDir):
    # File is within parent directory
    pass
```

#### removeBlackImages.py - Black Image Detection

Detects and removes black/corrupt images using histogram analysis.

**Features:**
- Histogram-based black image detection
- Configurable threshold
- Moves black images to `BlackImages/` subdirectory
- Dry-run support
- Preserves directory structure

**Usage:**
```bash
# Basic usage
python3 removeBlackImages.py --source ~/Photos

# With custom threshold
python3 removeBlackImages.py --source ~/Photos --threshold 0.95

# Dry run to preview
python3 removeBlackImages.py --source ~/Photos --dry-run
```

**Detection Algorithm:**
```python
from PIL import Image
import numpy as np

def isBlackImage(imagePath, threshold=0.90):
    """Check if image is predominantly black."""
    try:
        img = Image.open(imagePath).convert('L')  # Grayscale
        histogram = img.histogram()
        
        # Count dark pixels (0-25 intensity)
        darkPixels = sum(histogram[:26])
        totalPixels = sum(histogram)
        
        blackRatio = darkPixels / totalPixels
        return blackRatio > threshold
    except Exception as e:
        print(f"Error processing {imagePath}: {e}")
        return False
```

### findDuplicateImages.py

Finds duplicate images using perceptual hashing.

**Features:**
- Uses `imagehash` library for perceptual hashing
- Configurable hash size and threshold
- Groups similar images
- Moves duplicates to `Duplicates/` subdirectory
- Keeps original, moves duplicates

**Usage:**
```bash
# Basic usage
python3 findDuplicateImages.py --source ~/Photos

# With custom sensitivity
python3 findDuplicateImages.py --source ~/Photos --hash-size 16 --threshold 5

# Dry run
python3 findDuplicateImages.py --source ~/Photos --dry-run
```

**Hashing Strategy:**
```python
import imagehash
from PIL import Image

def hashImage(imagePath, hashSize=8):
    """Generate perceptual hash for image."""
    img = Image.open(imagePath)
    phash = imagehash.phash(img, hash_size=hashSize)
    return phash

def findDuplicates(sourceDir, hashSize=8, threshold=5):
    """Find duplicate images by hash similarity."""
    hashes = {}
    duplicates = {}
    
    for imageFile in sourceDir.glob("*.jpg"):
        imgHash = hashImage(imageFile, hashSize)
        
        # Check for similar hashes
        for existingHash, existingFile in hashes.items():
            if imgHash - existingHash <= threshold:
                # Found duplicate
                duplicates.setdefault(existingFile, []).append(imageFile)
                break
        else:
            # New unique image
            hashes[imgHash] = imageFile
    
    return duplicates
```

### findDuplicateVideos.py

Finds duplicate videos using file size and duration comparison.

**Features:**
- Compares file size and duration
- Configurable tolerance
- Groups similar videos
- Moves duplicates to `Duplicates/` subdirectory

**Usage:**
```bash
python3 findDuplicateVideos.py --source ~/Videos --dry-run
```

#### recoveryCommon.py - Shared Utilities

Shared constants and helper functions for the recovery pipeline.

**File Type Detection:**
```python
from recoveryCommon import isImage, isVideo, IMAGE_EXTS, VIDEO_EXTS

# Supported formats
IMAGE_EXTS = {".jpg", ".jpeg", ".png", ".tif", ".tiff", ".bmp", ".gif", ".webp", ".heic", ".cr2", ".nef"}
VIDEO_EXTS = {".mp4", ".mov", ".avi", ".mkv", ".mpg", ".mpeg", ".mts", ".m2ts", ".wmv", ".3gp"}

# Check file types
if isImage(filePath):
    # Handle image
    pass

if isVideo(filePath):
    # Handle video
    pass
```

**Path Utilities:**
```python
from recoveryCommon import isRelativeTo

# Python 3.8-compatible relative path checking
if isRelativeTo(filePath, parentDir):
    # File is within parent directory
    pass
```

#### recoveryPipeline.py - Pipeline Orchestration

Main script that orchestrates the full recovery workflow.

**Usage:**
```bash
# Run full pipeline
python3 recoveryPipeline.py --source ~/recovered_photos

# With custom options
python3 recoveryPipeline.py --source ~/recovered_photos --dry-run

# Skip certain steps
python3 recoveryPipeline.py --source ~/recovered_photos --skip-dedup
```

**Dependencies:**
```bash
cd recoveryTools
pip install -r requirements.txt
# Installs: Pillow>=9.0.0, imagehash>=4.3.1, numpy>=1.20.0, ffmpeg-python>=0.2.0
```

## Development Workflow

### Testing Bash Scripts

**Always test in safe environment first:**
```bash
# Create test directory
mkdir -p ~/test_migration
cp -r ~/sample_files ~/test_migration/

# Run script on test directory
cd ~/test_migration
bash /path/to/organiseHome.sh

# Verify results
ls -la ~/test_migration/
```

### Testing Python Scripts

```bash
# Create test data
mkdir -p ~/test_photos
cp sample_images/* ~/test_photos/

# Run with dry-run first
python3 removeBlackImages.py --source ~/test_photos --dry-run

# Run actual processing
python3 removeBlackImages.py --source ~/test_photos

# Verify results
ls ~/test_photos/BlackImages/
```

### Testing recoveryTools

```bash
# Test individual tools
cd recoveryTools

# Filter black images
python3 filterBlackImages.py --source ~/test_data --dry-run

# Deduplicate images
python3 dedupeImages.py --source ~/test_data --dry-run

# Full pipeline
python3 recoveryPipeline.py --source ~/test_data --dry-run
```

### Integration Testing

```bash
# Full pipeline test
mkdir -p ~/test_recovery
cp -r ~/sample_photos ~/test_recovery/

# Step 1: Remove black images
python3 removeBlackImages.py --source ~/test_recovery

# Step 2: Find duplicates
python3 findDuplicateImages.py --source ~/test_recovery

# Verify clean directory
ls ~/test_recovery/
```

## Common Tasks

### Adding New Recovery Tool

1. Create Python script following template:
```python
#!/usr/bin/env python3
import argparse
from pathlib import Path

def main():
    parser = argparse.ArgumentParser(description="Tool description")
    parser.add_argument("--source", required=True)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    
    sourceDir = Path(args.source).expanduser().resolve()
    if not sourceDir.is_dir():
        raise SystemExit(f"Not a directory: {sourceDir}")
    
    processTool(sourceDir, args.dry_run)

def processTool(sourceDir, dryRun):
    """Implement tool logic."""
    filteredDir = sourceDir / "FilteredItems"
    if not dryRun:
        filteredDir.mkdir(exist_ok=True)
    
    # Process files
    for item in sourceDir.iterdir():
        if shouldFilter(item):
            target = filteredDir / item.name
            if dryRun:
                print(f"Would move: {item} -> {target}")
            else:
                item.rename(target)

if __name__ == "__main__":
    main()
```

2. Add tests
3. Update documentation
4. Test with real data (carefully!)

### Adding New Bash Script

1. Start with safety header:
```bash
#!/usr/bin/env bash
set -euo pipefail
```

2. Add helper functions
3. Implement main logic with clear progress messages
4. Test in isolated environment
5. Add to documentation

## Safety Guidelines

> **Note:** For generic safety patterns, see [Bash Scripting](agent-instructions.md#bash-scripting) and [Security Considerations](agent-instructions.md#security-considerations) in the generic guidelines.

### Project-Specific Safety Considerations

- **Home directory migrations**: Always test in isolated directories first
- **Recovery tools**: Process in-place to avoid data loss; use `--dry-run` before actual runs

## Troubleshooting

### Bash Script Issues

**Problem:** Script fails with "unbound variable"

**Solution:** Check all variables are set:
```bash
sourceDir="${1:-}"
if [ -z "$sourceDir" ]; then
    echo "Error: No source directory specified"
    exit 1
fi
```

**Problem:** Paths with spaces cause issues

**Solution:** Always quote variables:
```bash
mv "$sourceFile" "$targetDir/"  # Correct
mv $sourceFile $targetDir/      # Wrong!
```

### Python Script Issues

**Problem:** Path resolution fails

**Solution:** Use proper exception handling:
```python
try:
    sourceDir = Path(args.source).expanduser().resolve(strict=True)
except Exception as e:
    raise SystemExit(f"Invalid path: {e}")
```

**Problem:** Out of memory with large image collections

**Solution:** Process in batches:
```python
from itertools import islice

def process_in_batches(files, batch_size=100):
    iterator = iter(files)
    while batch := list(islice(iterator, batch_size)):
        for file in batch:
            process_file(file)
```

## Versioning and releases

This repository has **one version for everything in it**, and every branch of
work gets its own number in it ([ADR 008](../project/adr/008-repositoryVersion.md),
[ADR 009](../project/adr/009-branchVersions.md)). Numbering follows the
alpha-version rules of the managed `documentation/howToRelease.md`, with one
exception: there are no release branches. Each branch is squash-merged
straight into `main`, so `main` carries the number of the last merged branch,
and every merge is tagged.

### Version numbers

- `VERSION` at the repository root is the only version source. Tools never
  keep their own version numbers; what changed for each tool goes in
  `documentation/releaseNotes.md`.
- A release is `X.Y` (`X.Y.Z` only for a hotfix). Branches of work between
  releases are numbered as alpha versions of the next release: after `1.3`,
  `1.4a1`, `1.4a2` and so on. `1.3a1` would come *before* `1.3`, so it is never
  used for work after it.
- Bump the minor number for the next release as normal; use the major number
  only for a change that needs existing configuration or state to be migrated
  (set `VERSION` by hand to `2.0a1` on that branch).

### Numbering a branch

Every branch of work takes the next unused number as its **first commit**,
before any other change:

```bash
git switch -c feature/myChange main
branchVersion start            # preview the number it will take
branchVersion start --confirm  # set VERSION and commit it
```

`branchVersion` fetches `origin` and picks the number after every version
already taken by a `v*` tag, by `main` or by any local or remote branch, so
two open branches never share a number; push the branch soon after numbering
it so other checkouts see the number. `branchVersion show` prints the
checkout's version and the next free number.

If `VERSION` conflicts when a branch is rebased or merged, keep the branch's
own number: it identifies the branch's work.

### Tagging merged work

After a branch's pull request is squash-merged, tag the merge commit with the
branch's number so the version always finds the work:

```bash
git fetch origin && git switch main && git pull --ff-only
branchVersion tag              # preview
branchVersion tag --confirm    # annotated tag v<VERSION>, pushed to origin
```

The tag message is `<version>: <merge commit subject>`, so `git tag -n1`
lists each version with its pull request. Tags are never moved, deleted or
reused.

### Reporting the version

Every tool shows what is running at the start of its output and logs:

- Bash: `source "<repository root>/repoVersion.sh"`, then
  `repoVersionDescribe`.
- Python: `from repoVersion import repoVersion`, then `repoVersion()`.

Both print `git describe` against the version tags, with the branch's own
`VERSION` when it has moved on from the tag it follows:

| Output | Meaning |
| --- | --- |
| `v1.4a2` | exactly the commit tagged v1.4a2 |
| `v1.4a2-4-g1a2b3c4` | 4 commits after v1.4a2 with `VERSION` unchanged |
| `1.4a3 (v1.4a2-1-g1a2b3c4)` | a branch numbered 1.4a3, or its merge not yet tagged |
| `…-dirty` | the checkout has uncommitted changes |
| `1.3 (1a2b3c4)` | no version tag is reachable; `VERSION` and the commit |
| `1.3` | not a git checkout; `VERSION` only |

`python3 ~/bin/repoVersion.py` prints the version of a machine's checkout.

### When to release

Tag a release only when the whole repository is in a good state on `main`:

- every piece of work meant for the release is merged into `main`, and no
  feature branch holds unmerged work that belongs in it;
- every test suite passes with no failures, including ones that seem
  unrelated: `./linuxBootstrap/tests/runTests.sh` (which includes the
  migrateToRaid tests), `python3 -m pytest tests`, and
  `conda run -n suggestUnwatched python -m pytest suggestUnwatched` (it has
  its own environment);
- the release notes describe every tool that changed since the last release.

### Making a release

1. On a branch, set `VERSION` to the release number, dropping the alpha
   suffix (`1.4a5` becomes `1.4`), and add the release to
   `documentation/releaseNotes.md`.
2. Run every test suite (see above); all must pass.
3. Open a pull request and squash-merge it into `main`.
4. Tag the merge commit with `branchVersion tag --confirm`, which makes the
   annotated `v1.4` tag and pushes it.
5. Never move, delete or reuse a published tag; fix mistakes with a new
   release. The next branch is numbered `1.5a1`.

### Deploying a release to a machine

Each machine runs the tools from its own `~/bin` checkout:

```bash
cd ~/bin && git fetch --tags origin
git switch --detach v1.4          # run exactly a release or tagged branch
git switch main && git pull --ff-only   # or follow main
python3 repoVersion.py            # confirm what is checked out
```

A machine left on a feature branch runs that branch's code; the version in the
tool header shows it.

## When Contributing

### Pre-commit Checklist
- [ ] Bash scripts: `shellcheck` passes
- [ ] Python scripts: All tests pass
- [ ] Tested in safe/isolated environment
- [ ] Dry-run mode tested (where applicable)
- [ ] Documentation updated
- [ ] No hardcoded paths
- [ ] Error handling appropriate
- [ ] Progress messages clear
- [ ] For recoveryTools: In-place processing pattern followed

### Code Review Focus
- **Safety first**: Destructive operations protected
- **Path handling**: Correct quotes and resolution
- **Error messages**: Helpful and actionable
- **Dry-run support**: Present where appropriate
- **In-place processing**: Subdirectories, not deletion (for recovery tools)

### Subproject-Specific Guidelines

#### recoveryTools
- Follow in-place processing pattern
- Move filtered items to subdirectories
- Support `--dry-run` flag
- Handle errors gracefully per file
- Use `recoveryCommon.py` for shared utilities
- Document supported file formats


## Resources

### Bash
- ShellCheck: https://www.shellcheck.net/
- Bash Guide: https://mywiki.wooledge.org/BashGuide

### Python
- pathlib documentation: https://docs.python.org/3/library/pathlib.html
- argparse guide: https://docs.python.org/3/library/argparse.html
- imagehash: https://github.com/JohannesBuchner/imagehash

### System
- Ubuntu documentation: https://help.ubuntu.com/
- Pop!_OS documentation: https://support.system76.com/

---

**Note**: This project prioritizes safety and recoverability. Always test in isolated environments, use dry-run modes, and preserve original data by moving to subdirectories rather than deleting.
