# google_mlkit_text_recognition refers to the Chinese, Devanagari, Japanese and
# Korean recognizers, which are separate downloads this app does not include
# (cards are read as Latin text). Without this the release build fails.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
