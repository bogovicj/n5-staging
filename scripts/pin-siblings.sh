#!/usr/bin/env bash
# usage: scripts/pin-siblings.sh [artifactId ...]
#
# Writes .mvn/maven.config so that every Maven build run from the repository
# root resolves each n5 artifact to the version of its local checkout, instead
# of whatever the modules' own POMs or pom-scijava declare.
#
# For each module listed in n5-all.xml it emits -D<artifactId>.version=<version>.
# Command-line properties override the same property in any POM, including
# inherited ones, so no POM is modified. Re-run after versions change.
#
# Artifacts named on the command line are NOT pinned.
#
# Parsing is plain text (sed/grep), which relies on each <module>, <artifactId>
# and <version> element being on one line, and on no commented-out modules.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
except=" $* "

# Print the project's own <$2>: drop the <parent> block, keep only the POM
# header (before properties/dependencies/build, so dependency or plugin
# versions are never matched), and take the first match.
project_element() {
	sed '/<parent>/,/<\/parent>/d' "$1" \
		| sed -n '1,/<\(properties\|dependencies\|dependencyManagement\|build\)>/p' \
		| grep -m1 -o "<$2>[^<]*" | sed "s/<$2>//"
}

parent_version() {
	sed -n '/<parent>/,/<\/parent>/p' "$1" | grep -m1 -o '<version>[^<]*' | sed 's/<version>//'
}

mkdir -p .mvn
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

for module in $(grep -o '<module>[^<]*' n5-all.xml | sed 's/<module>//'); do
	pom="$module/pom.xml"
	artifact="$(project_element "$pom" artifactId)"
	version="$(project_element "$pom" version || true)"
	[ -n "$version" ] || version="$(parent_version "$pom")"  # inherited
	[[ "$except" == *" $artifact "* ]] && continue
	echo "-D${artifact}.version=${version}" >> "$tmp"
done

mv "$tmp" .mvn/maven.config
trap - EXIT
echo "Wrote $PWD/.mvn/maven.config:"
cat .mvn/maven.config
