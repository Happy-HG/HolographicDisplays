// Added by Happy-HG, 2026, for the Happy-HG fork of HolographicDisplays (GPL-3.0, see LICENSE.txt).
package com.happyhg.jdk25.hd;

/**
 * HappyHG fix for HolographicDisplays 2.x on Java 9 and newer.
 * Replaces ReflectionUtils.getStackTraceElement(int), which reflected on the private Throwable.getStackTraceElement(int) that JDK 9 removed.
 * Same frame numbering as the original: there frame 0 was ReflectionUtils.getStackTraceElement itself, so here we skip one more
 * (frame 0 = this method, 1 = ReflectionUtils.getStackTraceElement, 2 = its caller ...).
 */
public final class StackHelper {
    private static final StackWalker WALKER = StackWalker.getInstance();

    private StackHelper() {
    }

    public static StackTraceElement element(int index) {
        return WALKER.walk(s -> s.skip(index + 1L).findFirst()).map(StackWalker.StackFrame::toStackTraceElement).orElse(null);
    }
}
