{
  version ? "22.1.4_20260825",
  hash ? "sha256-NPoXoSzN/Esjw2kortge9r1SrzBaUkbt83EsxZEpGXs=",
  stdenv,
  lib,
  fetchurl,
  makeWrapper,
}:
assert stdenv.system == "x86_64-linux";
stdenv.mkDerivation rec {
  pname = "libllvm";
  inherit version;
  src = fetchurl {
    url = "https://github.com/espressif/llvm-project/releases/download/esp-${version}/libs-clang-esp-${version}-x86_64-linux-gnu.tar.xz";
    inherit hash;
  };

  buildInputs = [ makeWrapper ];

  phases = [
    "unpackPhase"
    "installPhase"
  ];

  installPhase = ''
    cp -r . $out
  '';

  meta = with lib; {
    description = "Xtensa LLVM tool chain libraries";
    homepage = "https://github.com/espressif/llvm-project";
    license = licenses.gpl3;
  };
}
