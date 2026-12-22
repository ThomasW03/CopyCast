{
  lib,
  flutter350,
  mpv-unwrapped,
}:
flutter350.buildFlutterApplication (finalAttrs: {
  pname = "copycast_app";
  name = "CopyCast-TV";
  mainProgram = "copycast_app";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../../app;
    fileset = lib.fileset.unions [
      ../../app/lib
      ../../app/pubspec.yaml
      ../../app/pubspec.lock

      ../../app/linux
      ../../app/assets
    ];
  };

  buildInputs = [mpv-unwrapped];

  autoPubspecLock = finalAttrs.src + "/pubspec.lock";
})
