# Keep the Flutter embedding and Play Core split installs (used by deferred
# components) from being stripped by R8 in release builds.
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-dontwarn io.flutter.embedding.**

# Play Core may be referenced even when split installs are not used.
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# just_audio uses androidx.media3 (ExoPlayer) via reflection in the extractor
# pipeline; missing keep rules typically surface only at runtime as "no source
# found" or codec errors. Keep all of Media3 to be safe.
-keep class androidx.media3.** { *; }
-dontwarn androidx.media3.**
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.just_audio.**

# audio_session (transitive dep of just_audio).
-keep class com.ryanheise.audio_session.** { *; }
-dontwarn com.ryanheise.audio_session.**

# google_fonts uses HTTP loader; keep its plugin classes.
-dontwarn io.flutter.plugins.**
