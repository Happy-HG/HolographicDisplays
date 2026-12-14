// Modified by Happy-HG, 2026: getStackTraceElement uses StackWalker (Java 9+) via com.happyhg.jdk25.hd.StackHelper.
package com.gmail.filoghost.holographicdisplays.util;

import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.Map;

import com.happyhg.jdk25.hd.StackHelper;

public class ReflectionUtils {

	@SuppressWarnings({ "rawtypes", "unchecked" })
	public static void putInPrivateStaticMap(Class<?> clazz, String fieldName, Object key, Object value) throws Exception {
		Field field = clazz.getDeclaredField(fieldName);
		field.setAccessible(true);
		Map map = (Map) field.get(null);
		map.put(key, value);
	}

	public static void setPrivateField(Class<?> clazz, Object handle, String fieldName, Object value) throws Exception {
		Field field = clazz.getDeclaredField(fieldName);
		field.setAccessible(true);
		field.set(handle, value);
	}
	
	public static Object getPrivateField(Class<?> clazz, Object handle, String fieldName) throws Exception {
		Field field = clazz.getDeclaredField(fieldName);
		field.setAccessible(true);
		return field.get(handle);
	}
	
	private static Method getStackTraceElementMethod;
	private static Method getStackTraceDepthMethod;
	
	private static boolean stackTraceErrorPrinted;
	
	/**
	 * If you only need one stack trace element this is faster than Throwable.getStackTrace()[element],
	 * it doesn't generate the full stack trace.
	 */
	public static StackTraceElement getStackTraceElement(int index) {
		// HappyHG jdk25.1: Throwable.getStackTraceElement(int) no longer exists on JDK 9+, the reflection below always failed on
		// JDK 25 and getId() never returned its fake id. StackHelper (StackWalker, Java 9+) keeps the same frame numbering; when it cannot
		// load (Java 8) or fails, null is returned as the original did on failure (without the one-time warning).
		try {
			return StackHelper.element(index);
		} catch (Throwable t) {
			return null;
		}
	}
}
