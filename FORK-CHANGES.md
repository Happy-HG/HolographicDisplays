# HolographicDisplays 2.2.6 - Happy-HG maintenance fork

This is a maintenance fork of HolographicDisplays 2.2.6 by Happy-HG. The upstream repository,
https://github.com/filoghost/HolographicDisplays, is archived and takes no changes; its current
code (3.x) no longer supports Minecraft 1.8. This branch keeps 2.2.6 working on 1.8.8 servers
that run a modern Java and a modern ProtocolLib. It is not affiliated with the original author.

- Base: upstream commit `81fb3ef0282f3c0f6f37d7b49b035e870ea72623` ("Update for spigot 1.12",
  2017-06-08), which matches the released 2.2.6 jar.
- Date of this branch: 2026-12-14.

## Supported versions

- Used in production on PandaSpigot 1.8.8 (build 1afa565) with Java 25, ProtocolLib 5.4.0 and
  ViaVersion.
- Java 8 still loads the plugin (the StackWalker helper is skipped there, as described below).
- Not tested: other server versions supported by 2.2.6 (1.6.4 - 1.12), plain Spigot 1.8.8 (see
  change 2), Paper 1.13 and newer (2.2.6 never supported them).

## Changes against 2.2.6

1. **Java 9+**: `ReflectionUtils.getStackTraceElement(int)` reflected on the private
   `Throwable.getStackTraceElement(int)`, removed in Java 9, so it always failed and the 1.8
   armor stand's `getId()` never returned its fake id. It now uses `StackWalker` through
   `com.happyhg.jdk25.hd.StackHelper` with the same frame numbering.
2. **PandaSpigot 1.8.8**: `nms/v1_8_R3/EntityNMSArmorStand.getId()` recognises its caller by
   `EntityTrackerEntry.java` line numbers. The window is moved from Spigot's `137 < line < 147`
   to PandaSpigot build 1afa565's `145 < line < 152`. On plain Spigot 1.8.8 the old window is
   needed; other PandaSpigot builds may need another one.
3. **ProtocolLib 5.x on 1.8**: ProtocolLib 5.4.0's no-arg `WrappedDataWatcher()` fails on 1.8.8
   (it needs a 1.20-only constructor), which broke item lines sent through ProtocolLib. Below
   1.9 the watcher is now built from `DataWatcher((Entity) null)` (`com.happyhg.jdk25.hd.WatcherHelper`).
4. **ViaVersion**: the 1.8 item-line air-ticks metadata (index 1) is sent as a `Short`, the
   vanilla type, instead of an `Integer`, which made ViaVersion's 1.8 -> 1.9 rewriter throw
   `ClassCastException`.

Modified upstream files carry a `Modified by Happy-HG, 2026` line at the top; the two helper
classes are new.

## Building

Upstream 2.2.6 was an Eclipse project without a build file. `fork-build/build.sh` compiles the
changed and added classes (JDK 9+, Java 8 bytecode; `StackHelper` Java 9) and puts them into the
stock 2.2.6 jar, keeping every other entry:

    JAVA_HOME=/path/to/jdk-9-or-newer fork-build/build.sh HolographicDisplays-2.2.6.jar \
        spigot-1.8.8.jar ProtocolLib-4.2.0.jar ProtocolLib-5.4.0.jar out/HolographicDisplays.jar

The stock jar is checked by sha256 (`1d8a490f...`). The other jars are only compile classpath.

## Licence and credit

HolographicDisplays is written by filoghost and contributors and licensed under the GNU General
Public License v3.0; see `LICENSE.txt` (taken from the upstream repository). This fork is
distributed under the same licence.
