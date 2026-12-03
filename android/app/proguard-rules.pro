# Reglas de R8 para Aura.
# Las clases nativas de Aura se invocan desde el sistema (servicios declarados en el manifiesto).
-keep class com.aura.asistente.** { *; }
-keep class com.sun.jna.* { *; }
-keepclassmembers class * extends com.sun.jna.* { public *; }

# ML Kit: evita que R8 elimine clases opcionales de idiomas no incluidos.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
