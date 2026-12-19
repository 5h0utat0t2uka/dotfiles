{
  buildNpmPackage,
  lib,
  fetchurl,
  makeWrapper,
  nodejs,
  jq,
}:

buildNpmPackage rec {
  pname = "vscode-langservers-extracted";
  version = "4.10.0";
  src = fetchurl {
    url = "https://registry.npmjs.org/vscode-langservers-extracted/-/vscode-langservers-extracted-${version}.tgz";
    hash = "sha256-1uLQkNCcS5Hap06edGKj0/JE77lqpREQBM//pJ1tye8=";
  };
  sourceRoot = "package";
  postPatch = ''
    ${lib.getExe jq} --from-file ${./package-json.jq} package.json > package.json.tmp
    mv package.json.tmp package.json
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-GDGetnqFo4baxq1G3+vM78xjL3G2FETkNLixmmI0rTQ=";
  dontNpmBuild = true;
  npmFlags = [ "--loglevel=error" ];
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    pkgdir="$out/lib/node_modules/vscode-langservers-extracted"
    mkdir -p "$pkgdir/bin" "$pkgdir/lib" "$out/bin"
    cp -R package.json README.md LICENSE node_modules "$pkgdir"
    for lang in css eslint html json; do
      exe="vscode-$lang-language-server"
      cp "bin/$exe" "$pkgdir/bin/"
      cp -R "lib/$lang-language-server" "$pkgdir/lib/"
      makeWrapper ${nodejs}/bin/node "$out/bin/$exe" \
        --add-flags "$pkgdir/bin/$exe"
    done
    runHook postInstall
  '';
  meta = {
    description = "HTML/CSS/JSON/ESLint language servers extracted from VS Code";
    homepage = "https://github.com/hrsh7th/vscode-langservers-extracted";
    license = lib.licenses.mit;
    mainProgram = "vscode-html-language-server";
  };
}
