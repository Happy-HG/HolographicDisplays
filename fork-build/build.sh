#!/usr/bin/env bash
# Builds this fork's HolographicDisplays jar. Upstream 2.2.6 was an Eclipse project without a build
# file; this script compiles only the classes this fork changes or adds and swaps them into the stock
# HolographicDisplays 2.2.6 jar, keeping every other entry (other NMS versions included).
#
# Usage: fork-build/build.sh <stock HolographicDisplays-2.2.6.jar> <spigot-1.8.8.jar> <ProtocolLib 4.x jar> <ProtocolLib 5.x jar> <output.jar>
#   ProtocolLib 4.x: compile classpath of the plugin code (as upstream used); 5.x: for WatcherHelper.
# Needs: a JDK 9 or newer (set JAVA_HOME or have javac on PATH), python3.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
BASE_JAR="$1"; SPIGOT="$2"; PL4="$3"; PL5="$4"; OUT_JAR="$5"
JAVAC="${JAVA_HOME:+$JAVA_HOME/bin/}javac"
STOCK_SHA=1d8a490ff1cdf9a8e76a98e85e1aa60979c1a1327b800c86c0d04ad111290a00   # HolographicDisplays 2.2.6 release jar
[ "$(sha256sum "$BASE_JAR" | cut -d' ' -f1)" = "$STOCK_SHA" ] || { echo "REFUSE: $BASE_JAR is not the stock 2.2.6 jar (sha256 $STOCK_SHA)"; exit 2; }

P="$ROOT/HolographicDisplays/Plugin"
G=com/gmail/filoghost/holographicdisplays
CHANGED="$G/util/ReflectionUtils $G/nms/v1_8_R3/EntityNMSArmorStand $G/bridge/protocollib/current/ProtocolLibHookImpl"
ADDED="com/happyhg/jdk25/hd/StackHelper com/happyhg/jdk25/hd/WatcherHelper"

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/classes" "$WORK/stub/com/happyhg/jdk25/hd" "$WORK/stubc"
# StackHelper uses StackWalker (Java 9+). Everything else targets Java 8; on Java 8 ReflectionUtils catches the
# missing class and returns null. ReflectionUtils is compiled against a Java 8 signature stub of StackHelper.
"$JAVAC" -nowarn -encoding UTF-8 --release 9 -d "$WORK/classes" "$P/com/happyhg/jdk25/hd/StackHelper.java"
printf 'package com.happyhg.jdk25.hd;\npublic final class StackHelper { public static StackTraceElement element(int index) { return null; } }\n' > "$WORK/stub/com/happyhg/jdk25/hd/StackHelper.java"
"$JAVAC" -nowarn -encoding UTF-8 --release 8 -d "$WORK/stubc" "$WORK/stub/com/happyhg/jdk25/hd/StackHelper.java"
"$JAVAC" -nowarn -Xlint:-options -encoding UTF-8 --release 8 -cp "$PL5:$BASE_JAR:$SPIGOT" -d "$WORK/classes" "$P/com/happyhg/jdk25/hd/WatcherHelper.java"
"$JAVAC" -nowarn -Xlint:-options -encoding Cp1252 --release 8 -cp "$WORK/stubc:$WORK/classes:$BASE_JAR:$SPIGOT:$PL4" -d "$WORK/classes" \
	$(for c in $CHANGED; do echo "$P/$c.java"; done)
for c in $CHANGED $ADDED; do [ -f "$WORK/classes/$c.class" ] || { echo "BUILD FAILED: $c.class missing"; exit 1; }; done

python3 -I - "$BASE_JAR" "$WORK/classes" "$ROOT/HolographicDisplays/plugin.yml" "$OUT_JAR.tmp" $CHANGED $ADDED <<'PY'
import os, sys, zipfile
base, classes, pyml, out = sys.argv[1:5]
outer = sys.argv[5:]
FIXED = (2026, 12, 14, 0, 0, 0)   # fixed timestamps: same sources -> same jar
def ours(n):
    return any(n == o + '.class' or (n.startswith(o + '$') and n.endswith('.class')) for o in outer)
compiled = sorted(os.path.relpath(os.path.join(r, f), classes).replace(os.sep, '/') for r, _, fs in os.walk(classes) for f in fs)
stray = [c for c in compiled if not ours(c)]
if stray:
    sys.exit('BUILD FAILED: compiled classes outside the patch set: %s' % stray)
def entry(n):
    zi = zipfile.ZipInfo(n, FIXED); zi.compress_type = zipfile.ZIP_DEFLATED; zi.external_attr = 0o644 << 16
    return zi
with zipfile.ZipFile(base) as zin, zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as zout:
    for item in zin.infolist():
        if ours(item.filename):
            continue
        if item.filename == 'plugin.yml':
            zout.writestr(entry('plugin.yml'), open(pyml, 'rb').read())
        else:
            zout.writestr(item, zin.read(item.filename))
    for c in compiled:
        zout.writestr(entry(c), open(os.path.join(classes, c), 'rb').read())
print('wrote %d compiled classes into the stock jar' % len(compiled))
PY
mv -f "$OUT_JAR.tmp" "$OUT_JAR"
sed -n 's/^version: //p' "$ROOT/HolographicDisplays/plugin.yml" | tr -d '\r' | sed 's/^/version: /'
sha256sum "$OUT_JAR"
