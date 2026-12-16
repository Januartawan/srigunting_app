# Flutter rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }
-keep class io.flutter.pathprovider.** { *; }

# AndroidX Activity & EdgeToEdge
-keep class androidx.activity.** { *; }

# Google Play Core / Deferred Components (prevent R8 missing class errors)
-dontwarn com.google.android.play.core.**

# Preserve native method names
-keepclasseswithmembernames class * {
    native <methods>;
}

# Preserve generic signatures and annotations
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
