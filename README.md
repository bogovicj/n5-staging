# n5-staging
Aggregator project for n5 artifacts

Build and install all artifacts with

```
mvn -f n5-all.xml install
```

if working with SNAPSHOT versions, 

```
mvn -f n5-all.xml install -Denforcer.skip=true
```

## Scripts

- `scripts/clone.sh` clones the individual n5 repositories into the current directory, using
  `git clone` over ssh (`git@github.com:...`).
- `scripts/pin-siblings.sh [artifactId ...]` writes `.mvn/maven.config` so that Maven builds run from
  the repository root use each n5 module's local version (see [pin-siblings.sh](#pin-siblingssh)).
- `scripts/update.sh <submodule> <branch>` points a submodule at a branch.
- `scripts/checkout.sh` checks out each submodule at the commit this repository records for it
  (`git submodule update --init`), initializing any that are missing.

### checkout.sh

Switching branches in n5-staging (`git switch`, `git checkout`) does **not** change the submodules. 
Run `scripts/checkout.sh` afterwards to bring them in line with the branch you switched to:

```
git switch <branch>
scripts/checkout.sh
```

### pin-siblings.sh

Many modules declare their own `*.version` properties for the other n5 artifacts, so  building with this project might use
published versions instead of the checkouts here. `scripts/pin-siblings.sh` reads the module list from `n5-all.xml` and each
module's own version, then writes one `-D<artifactId>.version=<version>` line per module to `.mvn/maven.config`. Maven applies
that file to every build run from this directory, and command-line properties override POM properties, so no
POM is modified. Re-run it after a module's version changes.

```
scripts/pin-siblings.sh                # pin every module
scripts/pin-siblings.sh n5-hdf5        # pin everything except n5-hdf5
```
