# Keep AndroidX WorkManager & Room generated Database implementations (used by Google Mobile Ads)
-keep class * extends androidx.work.Worker
-keep class * extends androidx.work.InputMerger
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase
-keep class androidx.room.** { *; }
-keepclassmembers class * extends androidx.room.RoomDatabase {
    <init>(...);
}
-keep class * extends androidx.startup.Initializer {
    <init>();
}
-keep class androidx.startup.** { *; }

# Keep Biometric / local_auth classes in release builds
-keep class androidx.biometric.** { *; }

# Keep Google Mobile Ads classes
-keep class com.google.android.gms.ads.** { *; }
-keep class io.flutter.plugins.googlemobileads.** { *; }
