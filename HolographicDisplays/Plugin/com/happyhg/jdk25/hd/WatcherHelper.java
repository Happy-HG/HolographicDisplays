// Added by Happy-HG, 2026, for the Happy-HG fork of HolographicDisplays (GPL-3.0, see LICENSE.txt).
package com.happyhg.jdk25.hd;

import com.comphenix.protocol.utility.MinecraftReflection;
import com.comphenix.protocol.wrappers.WrappedDataWatcher;
import com.gmail.filoghost.holographicdisplays.util.MinecraftVersion;
import java.lang.reflect.Constructor;

/**
 * HappyHG fix datawatcher.1 for HolographicDisplays 2.2.6 with ProtocolLib 5.x on 1.8.
 * ProtocolLib 5.4.0's no-arg WrappedDataWatcher() builds its handle with DataWatcher(Entity, DataWatcher.Item[]), a constructor only 1.20.x has,
 * so on 1.8.8 it throws NullPointerException("constructor") and ProtocolLibHookImpl.sendCreateEntitiesPacket (an item line shown through the
 * visibility API) stops half way. Below 1.9 the handle is built the way ProtocolLib 5.2.0 did: new DataWatcher((Entity) null).
 * 1.9+ keeps the original call.
 */
public final class WatcherHelper {
    private static Constructor<?> legacy;   // nms DataWatcher(Entity), resolved on first use

    private WatcherHelper() {
    }

    public static WrappedDataWatcher newWatcher() {
        if (MinecraftVersion.isGreaterEqualThan(MinecraftVersion.v1_9)) {
            return new WrappedDataWatcher();
        }
        try {
            if (legacy == null) {
                legacy = MinecraftReflection.getDataWatcherClass().getConstructor(MinecraftReflection.getEntityClass());
            }
            return new WrappedDataWatcher(legacy.newInstance((Object) null));
        } catch (ReflectiveOperationException e) {
            throw new IllegalStateException("cannot create a 1.8 DataWatcher", e);
        }
    }
}
