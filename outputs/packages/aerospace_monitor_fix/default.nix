{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchzip,
  swift,
  swiftpm,
  apple-sdk,
}:
let
  rev = "c4bb185d277c86adb4939efdee7fab2ac32cf7e3";
  # Pinned to the fork's Package.resolved; use local dependencies for offline builds.
  dependencies = {
    HotKey = {
      url = "https://github.com/soffes/HotKey.git";
      version = "0.2.1";
      rev = "a3cf605d7a96f6ff50e04fcb6dea6e2613cfcbe4";
      hash = "sha256-t6HExQe+yXa951inZHfOILNsDrcFxNxPmrBhKtmL6eA=";
    };
    ISSoundAdditions = {
      url = "https://github.com/InerziaSoft/ISSoundAdditions.git";
      version = "2.0.1";
      rev = "4b555f0354e6c280917bae8a598a258efe87ab98";
      hash = "sha256-tCv5XtyMOq0ZOeNPaWXryTg57KsZCpyisc3NQziIQs0=";
    };
    swift-collections = {
      url = "https://github.com/apple/swift-collections.git";
      version = "1.6.0";
      rev = "a0cb0954ecb21e4e31b0070e6ed5674e8556685a";
      hash = "sha256-oLYfOxB4CGH5tTkNOi0IX3iHTO64YBoaFyu+/1I5HNE=";
    };
    TOMLDecoder = {
      url = "https://github.com/dduan/TOMLDecoder";
      version = "0.4.5";
      rev = "a2bbd2796fe3064e107de18cb56031052c4fa899";
      hash = "sha256-sazDC5JH+7v0S/ER0TeI5fAPpMj5tbyxYKiNxvsP5aE=";
    };
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "aerospace_monitor_fix";
  version = "0.21.3-unstable-2026-11-23";

  src = fetchFromGitHub {
    owner = "vantaboard";
    repo = "AeroSpace";
    inherit rev;
    hash = "sha256-okmLlEbGu9zWsKh8WC7VOsWbXdhl2/9MFc8ijMV59is=";
  };

  nativeBuildInputs = [
    swift
    swiftpm
  ];
  buildInputs = [ apple-sdk.privateFrameworksHook ];
  env.SWIFTPM_MACOS_MIN_DEPLOYMENT_TARGET = "13";

  postPatch = ''
    # SwiftPM excludes publicHeadersPath from compilation.
    mv Sources/PrivateApi/include/private.m Sources/PrivateApi/private.m
    substituteInPlace Package.swift \
      --replace-fail '-F/System/Library/PrivateFrameworks' "-F$SDKROOT/System/Library/PrivateFrameworks"
    # SDK 27's @State macro needs an Xcode-only plugin; use the property wrapper.
    cat > Sources/AppBundle/ui/NixState.swift <<'EOF'
    import SwiftUI
    typealias NixState<Value> = SwiftUI.State<Value>
    EOF
    substituteInPlace Sources/AppBundle/ui/{SecureInputView,VolumeView}.swift \
      --replace-fail '@State ' '@NixState '
  ''
  + lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: dep:
      let
        source = fetchzip {
          url = "${lib.removeSuffix ".git" dep.url}/archive/${dep.rev}.tar.gz";
          inherit (dep) hash;
        };
      in
      ''
        mkdir -p .dependencies
        ln -s ${source} .dependencies/${name}
        substituteInPlace Package.swift \
          --replace-fail 'url: "${dep.url}", exact: "${dep.version}"' 'path: ".dependencies/${name}"'
      ''
    ) dependencies
  );

  preBuild = ''
    printf '%s\n' '${finalAttrs.version}' '${rev}' '${builtins.substring 0 7 rev}' > .build-info.txt
    swiftpmFlagsArray+=(
      -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __aero_build
      -Xlinker "$PWD/.build-info.txt"
    )
  '';

  installPhase = ''
    runHook preInstall
    app="$out/Applications/AeroSpace.app/Contents"
    mkdir -p "$out/bin" "$app/MacOS" "$app/Resources"
    install -m755 "$(swiftpmBinPath)/aerospace" "$out/bin/aerospace"
    install -m755 "$(swiftpmBinPath)/AeroSpaceApp" "$app/MacOS/AeroSpace"
    cp docs/config-examples/default-config.toml "$app/Resources/"
    cat > "$app/Info.plist" <<EOF
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0"><dict>
      <key>CFBundleExecutable</key><string>AeroSpace</string>
      <key>CFBundleIdentifier</key><string>bobko.aerospace</string>
      <key>CFBundleName</key><string>AeroSpace</string>
      <key>CFBundlePackageType</key><string>APPL</string>
      <key>CFBundleShortVersionString</key><string>${finalAttrs.version}</string>
      <key>CFBundleVersion</key><string>1</string>
      <key>LSMinimumSystemVersion</key><string>13.0</string>
      <key>LSUIElement</key><true/>
    </dict></plist>
    EOF
    runHook postInstall
  '';

  meta = {
    description = "AeroSpace with the requested-window focus fix";
    homepage = "https://github.com/vantaboard/AeroSpace/tree/fix-101-key-requested-window";
    license = lib.licenses.mit;
    mainProgram = "aerospace";
    platforms = lib.platforms.darwin;
  };
})
