package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMBigNumBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMBigNum");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native String __EXT_JNI____bignum_native_version();
    public static native double __EXT_JNI____bignum_native_ready();
    public static native String __EXT_JNI____bignum_native_last_error();
    public static native String __EXT_JNI____bignum_native_parse(String a);
    public static native String __EXT_JNI____bignum_native_add(String a, String b);
    public static native String __EXT_JNI____bignum_native_sub(String a, String b);
    public static native String __EXT_JNI____bignum_native_mul(String a, String b);
    public static native String __EXT_JNI____bignum_native_div(String a, String b);
    public static native String __EXT_JNI____bignum_native_mod(String a, String b);
    public static native String __EXT_JNI____bignum_native_pow(String a, double p);
    public static native String __EXT_JNI____bignum_native_sqrt(String a);
    public static native String __EXT_JNI____bignum_native_gcd(String a, String b);
    public static native String __EXT_JNI____bignum_native_factorial(double n);
    public static native double __EXT_JNI____bignum_native_cmp(String a, String b);
    public static native String __EXT_JNI____bignum_native_format(String a, String sep);
    public static native double __EXT_JNI____bignum_native_digits(String a);
}