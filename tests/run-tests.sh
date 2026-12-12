#!/bin/sh
#
# Copyright (c) 2026 Joe Abley
#
# Permission to use, copy, modify, and distribute this software for any
# purpose with or without fee is hereby granted, provided that the above
# copyright notice and this permission notice appear in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
# WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
# MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
# ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
# WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
# OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
#
# Where any part of this software is not protected by copyright, the
# author claims no rights in it, and anyone may use, copy, modify and
# distribute it for any purpose without restriction. The disclaimer
# above applies to it too.
#
# run-tests.sh: the tests for tools/check-ids, and check-ids itself run
# over the real documents.
#
# Usage: tests/run-tests.sh
#
# Each directory in tests/check-ids is a case. base holds a small,
# correct set of documents; every other case is laid over a copy of base
# and changes one thing. A case may hold:
#
#   docs/...   files that replace or add to base's
#   remove     paths to delete from the copy, one per line
#   args       arguments to give check-ids
#   expected   what check-ids prints, then "exit" and its exit status
#
# check-ids works from the directory above its own, so each case gets a
# scratch tree with its own copy of the script. SH, sh by default, runs
# check-ids; it may carry options, such as "bash --posix".
#
# Written for POSIX sh. Prints TAP; exits 0 if every test passes.

set -u

cd "$(dirname "$0")/.."

SH=${SH:-sh}
top=$(pwd)
cases=tests/check-ids
scratch=$(mktemp -d "${TMPDIR:-/tmp}/ruru-tests.XXXXXX") || exit 1
trap 'rm -rf "$scratch"' EXIT
trap 'exit 1' HUP INT TERM

n=0
failed=0

ok() {
  n=$((n + 1))
  echo "ok $n - $1"
}

notok() {
  n=$((n + 1))
  failed=$((failed + 1))
  echo "not ok $n - $1"
}

for c in "$cases"/*/
do
  c=${c%/}
  name=${c##*/}
  t=$scratch/$name
  mkdir -p "$t/tools"
  cp "$top/tools/check-ids" "$t/tools/"
  cp -R "$cases/base/docs" "$t/"
  if [ "$name" != base ] && [ -d "$c/docs" ]
  then
    cp -R "$c/docs" "$t/"
  fi
  for f in "$c"/*
  do
    case ${f##*/} in
      docs | remove | args | expected)
        ;;

      *)
        cp -R "$f" "$t/"
        ;;
    esac
  done
  if [ -f "$c/remove" ]
  then
    while read -r f
    do
      rm -rf "${t:?}/$f"
    done <"$c/remove"
  fi
  args=
  if [ -f "$c/args" ]
  then
    args=$(cat "$c/args")
  fi
  # shellcheck disable=SC2086
  (cd "$t" && $SH tools/check-ids $args) >"$t.out" 2>&1
  echo "exit $?" >>"$t.out"
  if cmp -s "$c/expected" "$t.out"
  then
    ok "$name"
  else
    notok "$name"
    diff "$c/expected" "$t.out" | sed 's/^/# /'
  fi
done

# shellcheck disable=SC2086
if $SH tools/check-ids >"$scratch/real.out" 2>&1
then
  ok "the documents in docs"
else
  notok "the documents in docs"
  sed 's/^/# /' "$scratch/real.out"
fi

echo "1..$n"
if [ "$failed" -gt 0 ]
then
  echo "# $failed of $n failed"
  exit 1
fi
