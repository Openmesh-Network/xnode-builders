{ lib, helpers, wrapPackage }:
{
  appBuilder,
  system,
  pkgs,
  app,
  appArgs ? null,
}:
let
  rawArgs = if appArgs != null then appArgs else (app.getArgs or (_: { })) { inherit pkgs; };
  normalized = helpers.normalizeAppArgs {
    inherit pkgs app;
    appArgs = rawArgs;
  };
  output = appBuilder {
    inherit
      system
      pkgs
      app
      ;
    appArgs = normalized.appArgs;
  };
  passthru =
    (lib.optionalAttrs (output ? extra) output.extra)
    // (lib.optionalAttrs (output ? update) { inherit (output) update; });
  # Default the main program to the name of the application so that
  # `lib.getExe` works even when the builder does not set one. The helper
  # preserves a value that the builder or the user already provided.
  package = wrapPackage { inherit pkgs; } {
    package = helpers.withMainProgram app.name output.package;
    env = normalized.env;
    rpath = normalized.rpath;
    passthru = passthru;
  };
in
output
// {
  inherit package;
  inherit (normalized)
    appArgs
    env
    rpath
    src
    override
    ;
}
