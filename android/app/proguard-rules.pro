# Shrinker rules for the release build.

# Camera text reading (google_mlkit_text_recognition) refers to the Chinese,
# Devanagari, Japanese and Korean readers, which are optional and not in the
# app: only the Latin one is, for IMEIs and serial numbers. Without these
# lines R8 stops the build on the missing classes.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Repair alarms and reminders (flutter_local_notifications). The plugin stores
# each scheduled notification with Gson, which reads generic types at run time.
# R8 strips those, and the alarm then fails to be set (or to ring) in the
# release app while working fine in a debug build.
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
