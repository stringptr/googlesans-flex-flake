{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

let
  version = "4.007";
  releaseBase = "https://github.com/googlefonts/googlesans-flex/releases/download/v${version}";
  taggedRawBase = "https://raw.githubusercontent.com/googlefonts/googlesans-flex/v${version}";

  fetchReleaseAsset =
    file: hash:
    fetchurl {
      url = "${releaseBase}/${file}";
      inherit hash;
    };

  mainZip = fetchReleaseAsset "GoogleSansFlex-v${version}.zip" "sha256-tzdRMb/8Xqrr62XGlSm6EOf3qZYrkTSI9u81xDLOGck=";
  androidZip =
    fetchReleaseAsset "GoogleSansFlex-v${version}.Android.zip" "sha256-kc1PQGlZrBjM/kmNkPJA/Yl8Va5aFD32mGA8ZNjdg0s=";
  figmaZip =
    fetchReleaseAsset "GoogleSansFlex-v${version}.figma.zip" "sha256-VlpFtrHi16rRRJM61apD9b03h7KhaN9hdQ+3WQL4kRc=";
  tvZip = fetchReleaseAsset "GoogleSansFlex-v${version}.tv.zip" "sha256-bQL5VQaRmPVMlh9pgcpGMzwvtg+wVvZZfHJa7LOSs/E=";
  workspaceZip =
    fetchReleaseAsset "GoogleSansFlex-v${version}.workspace.zip" "sha256-/5ei76pkTI7llCJwTMnm5jxrwFokqV+Xman+HCUBg6k=";

  ofl = fetchurl {
    url = "${taggedRawBase}/OFL.txt";
    hash = "sha256-gxtuBBcFhzw+bvsYxMliArxByL5CpFbT0mxHq/FIFtA=";
  };

  trademarks = fetchurl {
    url = "${taggedRawBase}/TRADEMARKS.txt";
    hash = "sha256-1pq2ie1lqgQAZl3uW+Gl4YsgVztmbb7DlwktqVnIN1c=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "google-sans-flex";
  inherit version;

  # Prebuilt release assets: production VF plus the Android, Figma, TV and
  # Workspace variants, each into its own output so family names never collide.
  outputs = [
    "out"
    "android"
    "figma"
    "tv"
    "workspace"
  ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    runHook preInstall

    unpackFonts() {
      local zip="$1" dest="$2" tmp
      tmp="$(mktemp -d)"
      unzip -q "$zip" -d "$tmp"
      if [ -z "$(find "$tmp" -type f -name '*.ttf' -print -quit)" ]; then
        echo "error: no TTF files found in $zip" >&2
        exit 1
      fi
      mkdir -p "$dest"
      find "$tmp" -type f -name '*.ttf' -exec install -m444 -t "$dest" {} +
      rm -rf "$tmp"
    }

    unpackFonts ${mainZip} "$out/share/fonts/truetype/google-sans-flex"
    unpackFonts ${androidZip} "$android/share/fonts/truetype/google-sans-flex-android"
    unpackFonts ${figmaZip} "$figma/share/fonts/truetype/google-sans-flex-figma"
    unpackFonts ${tvZip} "$tv/share/fonts/truetype/google-sans-flex-tv"
    unpackFonts ${workspaceZip} "$workspace/share/fonts/truetype/google-sans-flex-workspace"

    for outDir in "$out" "$android" "$figma" "$tv" "$workspace"; do
      mkdir -p "$outDir/share/licenses/google-sans-flex"
      install -m444 -t "$outDir/share/licenses/google-sans-flex" ${ofl} ${trademarks}
    done

    runHook postInstall
  '';

  meta = {
    description = "Geometric sans-serif typeface with weight, width, slant, optical size, grade, and roundness axes";
    homepage = "https://github.com/googlefonts/googlesans-flex";
    license = lib.licenses.ofl;
    outputsToInstall = [ "out" ];
    platforms = lib.platforms.all;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
  };
}
