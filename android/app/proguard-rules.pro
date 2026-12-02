# Kept because R8 cannot see these are reachable.

# flutter_local_notifications serialises scheduled notifications with Gson, and
# reflection-based serialisation breaks silently under obfuscation — the
# reminders would simply stop firing after a restart, with no error anywhere.
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*

# Flutter's own entry points.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Suppresses warnings for the desugaring library's optional dependencies.
-dontwarn java.lang.invoke.**
-dontwarn javax.annotation.**

# Flutter's engine references Play Core's deferred-component API, which is not
# on the classpath because this app does not use deferred components. Without
# this, R8 fails the release build outright on the missing classes.
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
