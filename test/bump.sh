#!/bin/bash
# Tests bin/bump against archives made here. No network.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
export HULL_ARCHIVES="file://${tmp}/archives"
export HULL_BUMP_TEST=1
failed=0

check()
{
  if [[ "$2" == "$3" ]]
  then
    echo "ok    $1"
  else
    printf 'FAIL  %s\n--- expected\n%s\n--- got\n%s\n' "$1" "$2" "$3"
    failed=1
  fi
}

# archive <tag> <version in package.json>
archive()
{
  local dir="hull-${1#v}"
  mkdir -p "${tmp}/${dir}" "${tmp}/archives"
  printf '{\n\t"name": "@nik27/hull",\n\t"version": "%s",\n\t"private": true\n}\n' "$2" >"${tmp}/${dir}/package.json"
  tar -czf "${tmp}/archives/$1.tar.gz" -C "${tmp}" "${dir}"
}

# formula <lines between url and license>
formula()
{
  mkdir -p "${tmp}/tap/bin" "${tmp}/tap/Formula"
  cp "${root}/bin/bump" "${tmp}/tap/bin/bump"
  printf 'class Hull < Formula\n  url "https://example.com/v0.0.1.tar.gz"\n%s  license "Apache-2.0"\n\n  depends_on "node"\nend\n' "$1" >"${tmp}/tap/Formula/hull.rb"
}

# refuses <name> <exit code> <bump arguments...>: that exit code, and the formula is untouched
refuses()
{
  local name="$1" code="$2" before after got=0
  shift 2
  before="$(cat "${tmp}/tap/Formula/hull.rb")"
  "${tmp}/tap/bin/bump" "$@" >"${tmp}/out" 2>&1 || got=$?
  check "${name}: exit code" "${code}" "${got}"
  after="$(cat "${tmp}/tap/Formula/hull.rb")"
  check "${name}: formula unchanged" "${before}" "${after}"
}

archive v1.2.3 1.2.3
archive v1.2.4 1.2.3
sha256="$(shasum -a 256 "${tmp}/archives/v1.2.3.tar.gz" | cut -d ' ' -f 1)"
bumped="class Hull < Formula
  url \"${HULL_ARCHIVES}/v1.2.3.tar.gz\"
  sha256 \"${sha256}\"
  license \"Apache-2.0\"

  depends_on \"node\"
end"

formula $'  # TODO: `bin/bump v1.2.3` adds the sha256 once the tag is public\n'
"${tmp}/tap/bin/bump" v1.2.3 >/dev/null
got="$(cat "${tmp}/tap/Formula/hull.rb")"
check "first bump adds the sha256" "${bumped}" "${got}"

formula $'  sha256 "old"\n  revision 2\n'
"${tmp}/tap/bin/bump" v1.2.3 >/dev/null
got="$(cat "${tmp}/tap/Formula/hull.rb")"
check "a later bump replaces the sha256 and drops the revision" "${bumped}" "${got}"

refuses "no tag" 2
refuses "a tag without v" 2 1.2.3
refuses "a tag with a suffix" 2 v1.2.3-rc.1
refuses "a tag with no archive" 37 v9.9.9
refuses "another version in package.json" 1 v1.2.4
export HULL_BUMP_TEST=
refuses "an archive address that is not https" 1 v1.2.3

exit "${failed}"
