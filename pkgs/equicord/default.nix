{
  fetchFromGitHub,
  fetchPnpmDeps,
  equicord,
  pnpm_11,
  ...
}: let
  version = "2026-12-14";

  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    tag = version;
    hash = "sha256-7atUv9xLVwEKstT3jKnNgaYGO9Ezd8WUBWnHk7KRIcQ=";
  };

  stripPeerOverrides = ''
    sed -i -E "/^[[:space:]]*(['\"]?)[^:'\"]+:peer\1:/d" pnpm-workspace.yaml pnpm-lock.yaml
  '';

  pnpmDeps = fetchPnpmDeps {
    inherit (equicord) pname;
    inherit version src;
    pnpm = pnpm_11;
    fetcherVersion = 5;
    prePnpmInstall = stripPeerOverrides;
    hash = "sha256-Fn+jx8wTrQVKkYq3wCBSEjst7ghtrkIjkUVJz/pUaiE=";
  };
in
  equicord.overrideAttrs (old: {
    inherit version src pnpmDeps;

    postPatch = (old.postPatch or "") + stripPeerOverrides;

    env =
      old.env
      // {
        EQUICORD_HASH = src.tag;
      };

    passthru =
      (old.passthru or {})
      // {
        inherit pnpmDeps;
      };
  })
