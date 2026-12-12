# ==============================================================================
# Flutter Core & Engine & App Classes
# ==============================================================================
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keep class com.roidnet.secretcodes.deviceinfo.** { *; }

# ==============================================================================
# Firebase & Google Play Services
# ==============================================================================
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# ==============================================================================
# In-App Purchases & Billing
# ==============================================================================
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**

# ==============================================================================
# HTTP & Coroutines (if used)
# ==============================================================================
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod, RuntimeVisibleAnnotations, RuntimeVisibleParameterAnnotations, RuntimeVisibleTypeAnnotations
-keep class kotlin.Metadata { *; }
-keep class androidx.window.** { *; }
-keep class androidx.startup.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }

# ==============================================================================
# Google Mobile Ads, UMP & Mediation Adapters
# ==============================================================================
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**
-keep class com.google.android.ump.** { *; }
-dontwarn com.google.android.ump.**
-keep class com.unity3d.ads.** { *; }
-keep class com.google.ads.mediation.unity.** { *; }
-dontwarn com.unity3d.ads.**
-dontwarn com.google.ads.mediation.unity.**

# ==============================================================================
# Generic Serialization / Models
# ==============================================================================
-keepclassmembers enum * { *; }
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}
