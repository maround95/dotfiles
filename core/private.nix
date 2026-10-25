{ inputs, lib, ... }:
let
  getModules = path:
    let
      value = lib.attrByPath path [ ] (inputs.secrets or { });
    in
    if builtins.isList value then value
    else throw "Secrets layer ${lib.concatStringsSep "." path} must be a list";
in
{
  flake.lib.core.secretsModulesFor =
    { family
    , system
    , outputName ? null
    , user ? null
    }:
    let
      basePath = [ "modules" "secrets" family system ];
      common = getModules (basePath ++ [ "common" ]);
      output =
        if outputName == null then
          [ ]
        else
          getModules (basePath ++ [ "outputs" outputName "modules" ]);
      homeUser =
        if family != "home" || outputName == null || user == null then
          [ ]
        else
          getModules (basePath ++ [ "outputs" outputName "users" user ]);
    in
    common ++ output ++ homeUser;
}
