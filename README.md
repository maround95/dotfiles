# Explicit output graph

The architecture is `outputs -> profiles -> aspects`:

- `outputs/` owns explicit output composition, accounts, state versions, and
  host-local hardware/disk files.
- `profiles/` explicitly composes reusable aspects; system profiles do not
  automatically select Home Manager profiles.
- `aspects/` owns reusable capabilities and integrations.
- `core/` owns the native module registry, channels, secrets loading, and three
  thin output constructors.

Directories are not auto-discovered. Companion files live alongside their
aspect's `default.nix`; single-file aspects stay single files.

## Registry and module arguments

`inputs.flake-parts.flakeModules.modules` provides the native
`flake.modules.<class>.<name>` registry. Classes are `nixos`, `darwin`, and
`homeManager`; `generic` is for downstream modules usable across families,
not flake-parts infrastructure. Local flake-parts modules are imported directly
and need not be exported as `flakeModules`.

Profiles and output-home files use direct path imports and one `flakeModules`
argument for the native registry. Existing aspect definitions can instead close
over the outer registry where natural. Modules also receive `inputs` and
`channels`, but no `flakeLib` or `outputName` argument. Secrets routing uses the
output name and explicit user keys at construction time. Normal native arguments
such as `pkgs`, `lib`, and `config` remain available.

## Channels and constructors

`core/pkgs.nix` defines one shared lazy `channels` map per system:
`stable`, `unstable`, and `unstable-small`. Flake-parts `pkgs` defaults to
`channels.unstable`. Modules use `channels.<name>` at the site needing another
channel; package sets are not stored in configuration options.

The `nixpkgs` input follows `unstable`, so NixOS modules and packages default to
the same source. `mainChannel` selects packages only; it does not switch the
NixOS module source away from `unstable`.

`flake.lib.core` exposes `mkNixosOutput`, `mkDarwinOutput`, and `mkHomeOutput`.
Each takes `name`, `system`, optional `mainChannel` (default `"unstable"`), and
explicit `modules`. They select packages with `withSystem`, attach secrets and
arguments, then call the upstream constructor. There is no universal dispatcher.

`mkHomeOutput` additionally takes `user` and optional `homeDirectory`. It sets
native HM account defaults: `/root`, `/Users/<user>` on Darwin, or `/home/<user>`
on Linux. Explicit directories and native HM module overrides are supported.
WSL is simply the explicit `profile-wsl` HM profile importing `wslu`.

## Identity and embedded Home Manager

The output `name` is a routing identity, not the hostname or account name.
Systems own `networking.hostName` and `users.users`; HM owns `home.username`
and `home.homeDirectory`. Use `pkgs.stdenv.hostPlatform` for platform facts.
There is no separate target/persona model or custom helper library.

NixOS and Darwin constructors accept an optional static `homes` map (default
`{ }`). The caller still explicitly imports the `homeManager` integration:

```nix
homes = {
  maroun = ./home/maroun.nix;
  root = ./home/root.nix;
};
modules = [
  config.flake.modules.nixos.homeManager
  ./local.nix
];
```

Each map value is an HM module containing explicit profiles, state versions, and
user overrides. System account declarations stay in system modules such as
`outputs/nova/local.nix`. The constructor attaches common/output/user secrets
while both the output name and user key are statically known, without reading
evaluation metadata or passing output identity through module arguments.

The map contributes `home-manager.users.<user>.imports` through normal native
module merging. Other system modules can still contribute to those same users;
it does not replace their configuration. An empty map adds no HM configuration,
so outputs without HM need no integration import. Embedded users needing private
layers must be declared in `homes`, not solely in another system module.

`aspects/home-manager.nix` owns upstream HM integration, shared `inputs`,
`channels`, and `flakeModules`, and the centralized system account-home fallback.
Explicit nonstandard account homes remain authoritative. Direct path imports
preserve native module deduplication without currying or manual module keys.

Hardware and disks remain host-local, for example
`outputs/ares/disko_config.nix`, `outputs/ares/l5p-16ach6h/`, and
`outputs/ares/local.nix`.

## Optional secrets

The optional secrets input exports lists at:

```nix
modules.secrets.<family>.<system>.common
modules.secrets.<family>.<system>.outputs.<outputName>.modules
modules.secrets.home.<system>.outputs.<outputName>.users.<user>
```

Families are `nixos`, `darwin`, and `home`. Imports layer common -> output ->
HM user. Missing layers yield `[]`; present layers must be lists, not `null`
or singleton modules. Normal Nix module merging applies (use `mkDefault`,
`mkForce`, etc. for priorities). Routing uses constructor identity, never
`networking.hostName` or inferred paths.

```nix
modules.secrets.home.x86_64-linux.common = [ ./home/common.nix ];
modules.secrets.home.x86_64-linux.outputs.nova.modules = [ ./home/nova.nix ];
modules.secrets.home.x86_64-linux.outputs.nova.users.root = [ ./home/nova-root.nix ];
```

Secrets modules use the same native module context: `pkgs`, `channels`, `inputs`,
and native host/account options. Only the available stub and cloned template
were audited, not the actual private repo. Private consumers must migrate any
old target/custom-lib/custom-home options or package helper arguments to these
native contracts before use. The template is maintained separately; it is not
a new flake input or gitlink.

## Desktop shell providers

The Hyprland and Mango integrations select their desktop shell independently:

```nix
custom.desktop.shells = {
  mango = "dms";
  hyprland = "waybar";
};
```

These are Nova's selections; other hosts retain Waybar. Embedded Home Manager
inherits the system selections so the Mango login wrapper and user configuration
agree. Standalone Home Manager can set the same options directly. To use Dux in
Hyprland too, change only `custom.desktop.shells.hyprland` to `"dms"`.

`waybar` selects the existing bar, launcher, Dunst, SwayOSD, wallpaper daemon and
clipboard watchers. `dms` selects the canonical `packages.<system>.dux-shell`
export, always sourced from the locked `unstable-small` channel, independent of
each host's main channel. Quickshell comes from the same package set. The
`duxshell` input supplies only matching 2.0 module and plugin sources.
Services start only for their assigned compositor sessions; both sets of
packages can remain installed when the sessions use different providers.
This assumes one graphical session per user at a time, not concurrent isolated
sessions sharing the same user service manager.

Build the selected Dux package independently with `nix build .#dux-shell`.
Update its package channel with `nix flake update unstable-small`; host main
channels do not change. The aspect asserts that Home Manager uses this canonical
package, and Mango's bindings reference the same export.

```nix
home-manager.users.maroun.custom.duxshell = {
  layout = "island"; # "bar", "island", or "frame"
  island = {
    floating = false;
    interactionMode = "click"; # or "hybrid"
    satellites = false;
  };
  theming = "wallust"; # or "static" for the built-in purple theme
  settingsMode = "declarative"; # or "seeded"
  settings = { }; # Additional upstream Dux settings
};
```

Dux 2.0 settings live under `~/.config/dms`. Declarative mode manages
`settings.json` with Nix; UI edits are not persistent configuration. Seeded mode
creates a writable settings file only when absent and leaves subsequent edits
alone. Back up/migrate existing preferences explicitly before changing ownership
modes; Home Manager will not silently replace an unmanaged settings file.
Session state remains unmanaged, and the wallpaper-hook plugin is declarative.

Wallust mode uses a custom Dux theme, with staged writes published atomically and
a Nightfox fallback for the first launch. Dux's global wallpaper-selection hook
runs Wallust; manual Wallust commands also update the theme while Dux is active.
There is one palette source, not automatic per-monitor palette arbitration.
Wallust snapshots its palette for later template regeneration without resetting
it on rebuild. Matugen is disabled in both theme modes; GTK/Qt theme ownership
remains unchanged.

Wallust exposes `custom.wallust.package` and `custom.wallust.settings`, links
colorschemes under `~/.config/wallust/colorschemes`, and generates templates for
Kitty, Rofi, Waybar, Hyprland, Neovim, Zellij, and Dunst as applicable. Initial
palette generation uses `custom.theme.colorscheme`; application aspects still
own their settings and consume those generated files.

`Super+A` launches applications, `Super+Q` closes the active window once, and
`Super+D` is unbound in both compositors. Nix owns compositor configuration: do
not run `dms setup` against the generated Mango wrapper. Dux does not change the
greeter, preferred compositor, or idle/lid/suspend policy.

## Consumer-owned system contracts

Aspects import the contracts they consume; hosts and broad profiles need not
pre-import them. The path-backed NixOS modules are
`aspects/primary-user/nixos.nix` and
`aspects/desktop-default-session/nixos.nix`. Their sibling `default.nix` files
register `flake.modules.nixos.primary-user` and
`flake.modules.nixos.desktop-default-session`. Repeated imports deduplicate
natively by module path.

The primary-user contract declares `custom.primaryUser` and
`custom.primaryUserExtraGroups`, applying requested groups to the selected
account. Consumers such as sudo and Docker import it themselves and contribute
their required groups through normal module merging.

Desktop/session consumers likewise import their session contract. It collects
`custom.desktop.sessions.<name>`. If multiple sessions are enabled,
`custom.desktop.preferred` selects one. Derived values are
`custom.desktop.displayManager.defaultSession` and `defaultSessionCmd`;
greetd consumes the latter.

## Evaluation-only tests

No builds, activations, or real private repo are needed:

```sh
for suite in core channels secrets desktop-shell aspects; do
  nix eval --impure --json --no-write-lock-file --expr "import ./tests/$suite.nix { flake = builtins.getFlake (toString ./.); }"
done
```

These cover native accounts/platforms/assertions, channel selection/laziness,
synthetic secrets layering and embedded routing, desktop provider behavior, and
standalone aspect composition with shared contracts.
