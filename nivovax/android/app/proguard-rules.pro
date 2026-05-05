# Flutter & Firebase ProGuard rules

# Keep Firebase classes
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Keep Flutter wrapper
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Kotlin coroutines
-keepclassmembers class kotlinx.coroutines.** { *; }

# Prevent stripping of model classes
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# SQLite
-keep class net.sqlcipher.** { *; }

-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**