# Свежий Postman поверх рецепта nixpkgs (там версия отстаёт).
# Последняя версия: curl -s 'https://dl.pstmn.io/api/version/latest?platform=linux64'
# Хэш: nix store prefetch-file https://dl.pstmn.io/download/version/<версия>/linux64
{ path, callPackage, fetchurl, postman }:

let
  version = "12.41.7";
in
(callPackage "${path}/pkgs/by-name/po/postman/linux.nix" {
  pname = "postman";
  inherit version;
  src = fetchurl {
    name = "postman-${version}.tar.gz";
    url = "https://dl.pstmn.io/download/version/${version}/linux64";
    hash = "sha256-3U7gV3NaRKadyqO1OabvYVaI+xeNJcB9XvXozwPCou4=";
  };
  passthru = { };
  inherit (postman) meta;
}).overrideAttrs (old: {
  # С 12.x в архиве есть встроенный postman-cli: shell-скрипт bin/postman и
  # файл language-server.source.ts, которые рецепт пытается патчить patchelf'ом
  # (маски "-name postman" и "*.so*"). Сужаем маски до настоящих ELF.
  postFixup =
    let
      fixed = builtins.replaceStrings
        [ "-name postman -o" "-name \\*.so\\*" ]
        [ "-path '*/share/postman/postman' -o" "-name \\*.so -o -name \\*.so.\\*" ]
        old.postFixup;
    in
    assert fixed != old.postFixup;
    fixed;
})
