# Project-specific R8 rules for Domino Shak.
# Flutter and its plugins ship their own consumer rules; keep this file small
# to avoid memory-heavy global optimizations or overly broad keep rules.

# The native method channel entry point is instantiated by the Flutter engine.
-keep class com.dominoshak.domino_shak.MainActivity { *; }
