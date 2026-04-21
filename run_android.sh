#!/bin/bash
# Helper script to run the Flutter app on Android emulator
# with proper Java environment configured

export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"

fvm flutter run -d emulator-5554
