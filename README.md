# Explicit output graph

The architecture is `outputs -> profiles -> aspects`:

- `outputs/` owns explicit output composition, accounts, state versions, and
  host-local hardware/disk files.
- `profiles/` explicitly composes reusable aspects; system profiles do not
  automatically select Home Manager profiles.
- `aspects/` owns reusable capabilities and integrations.
- `core/` owns the native module registry, channels, and three
  thin output constructors.

Directories are not auto-discovered. Companion files live alongside their
aspect's `default.nix`; single-file aspects stay single files.

## Registry and module arguments

`inputs.flake-parts.flakeModules.modules` provides the native
`flake.modules.<class>.<name>` registry. Classes are `nixos`, `darwin`, and
`homeManager`; `generic` is for downstream modules usable across families,
not flake-parts infrastructure. Local flake-parts modules are imported directly
and need not be exported as `flakeModules`.

Composition files are ordinary flake-parts modules, explicitly imported by their
directory entry points. They capture `config.flake.modules` from the outer
flake-parts scope and register downstream modules. Inner functions receive native
arguments such as `pkgs`, `lib`, and downstream `config`; only `inputs` and
`channels` are forwarded as extra arguments. There is no custom `flakeModules`,
`flakeLib`, or `outputName` argument, currying, or manual module keys.

```nix
{ config, ... }:
let
  home = config.flake.modules.homeManager;
in {
  flake.modules.homeManager.profile-shell-root = {
    imports = [ home.profile-base home.zsh home.readline ];
  };
}
```

Pure downstream implementations remain path-backed where useful, especially
shared option declarations that must deduplicate across repeated imports. For
example, Wallust composition captures its dependencies outside `home.nix`, while
the implementation and its option declarations remain in that imported file.
Simple aspects keep nested family definitions in one file. Waybar retains a
path-backed `home.nix` for its shared option declarations; Dux's repeated HM
implementation likewise lives in `aspects/duxshell/home.nix`. Nova composes the
full Hyprland profile plus `mango-apps`, rather than importing two full profiles
that would repeat the common app collection.

Concrete composition nodes are `flake.modules.nixos.{ares,nova,vega,zeus}` and
`flake.modules.darwin.lyra`. Host-specific HM nodes use `<host>-<user>` names:
`ares-maroun`, `ares-root`, `nova-maroun`, `nova-root`, `vega-maroun`, `vega-root`,
`zeus-maroun`, `zeus-root`, and `lyra-mdeeb` under `flake.modules.homeManager`.
Public and private definitions of the same node are combined by the native
deferred-module registry into an imports list.

## Channels and constructors

`core/pkgs.nix` defines one shared lazy `channels` map per system:
`stable`, `unstable`, and `unstable-small`. Flake-parts `pkgs` defaults to
`channels.unstable`. Modules use `channels.<name>` at the site needing another
channel; package sets are not stored in configuration options.

The `nixpkgs` input follows `unstable`, so NixOS modules and packages default to
the same source. `mainChannel` selects packages only; it does not switch the
NixOS module source away from `unstable`.

`flake.lib.core` exposes `mkNixosOutput`, `mkDarwinOutput`, and `mkHomeOutput`.
Each takes `system`, optional `mainChannel` (default `"unstable"`), and explicit
`modules`. They select packages with `withSystem`, attach `inputs` and `channels`
arguments, then call the upstream constructor. They know nothing about private
configuration; there is no output-name/homes routing API or universal dispatcher.

Concrete outputs evaluate their named node, for example:

```nix
flake.nixosConfigurations.nova = config.flake.lib.core.mkNixosOutput {
  system = "x86_64-linux";
  modules = [ config.flake.modules.nixos.nova ];
};
```

`mkHomeOutput` additionally takes `user` and optional `homeDirectory`. It sets
native HM account defaults: `/root`, `/Users/<user>` on Darwin, or `/home/<user>`
on Linux. Explicit directories and native HM module overrides are supported.
WSL is simply the explicit `profile-wsl` HM profile importing `wslu`.

## Identity and embedded Home Manager

Output attribute names and module node names do not set host/account identity.
Systems own `networking.hostName` and `users.users`; HM owns `home.username`
and `home.homeDirectory`. Use `pkgs.stdenv.hostPlatform` for platform facts.
There is no separate target/persona model or custom helper library.

Each named host module explicitly imports the `homeManager` integration and
attaches named user modules. In `outputs/nova/nixos.nix`, the outer module captures
`modules = config.flake.modules`, then registers composition like:

```nix
flake.modules.nixos.nova = {
  imports = [
    modules.nixos.homeManager
    # Explicit public profiles and host-local files...
    ./local.nix
  ];
  home-manager.users = {
    maroun.imports = [ modules.homeManager.nova-maroun ];
    root.imports = [ modules.homeManager.nova-root ];
  };
};
```

User composition files such as `outputs/nova/home/root.nix` register their named
HM nodes with explicit profiles, state versions, and overrides. System account
declarations stay in `outputs/nova/local.nix`.
Other system modules can still contribute to those same HM users through normal
native module merging. Outputs without HM simply omit the integration and user
composition. No user key or output identity is rediscovered during evaluation.

`aspects/home-manager.nix` owns upstream HM integration, shared `inputs`,
`channels`, and the centralized system account-home fallback.
Explicit nonstandard account homes remain authoritative. Direct path imports
preserve native module deduplication without currying or manual module keys.

Hardware and disks remain host-local, for example
`outputs/ares/disko_config.nix`, `outputs/ares/l5p-16ach6h/`, and
`outputs/ares/local.nix`.

## Optional secrets

The optional secrets input contributes an outer flake-parts module, explicitly
imported alongside this repository's architecture modules:

```nix
(inputs.secrets.flakeModules.default or { })
```

An absent export, including the currently locked older remote stub, is a safe
no-op. A private flake exports native contributions, for example:

```nix
flakeModules.default = {
  flake.modules = {
    nixos.profile-common = ./nixos/common.nix;
    nixos.nova = ./nixos/nova.nix;
    homeManager.profile-base = ./home/common.nix;
    homeManager.nova-root = ./home/nova-root.nix;
  };
};
```

Shared private behavior extends meaningful public profiles, rather than a
family/system lookup hierarchy. Platform-specific behavior belongs in explicit
native modules using native platform facts. Normal module priorities and merging
apply; there is no automatic specificity order. Do not import a node into itself
or read evaluated outputs to construct imports.

**Inheritance changes:** importing a named host or user node inherits both its
public and private contributions, even from an output with a different label.
There is no constructor-name routing boundary. Extend a shared profile for shared
behavior, or a specific host/user node for behavior owned by that composition.

Private downstream modules receive native arguments plus `inputs` and `channels`,
just like public modules. Private composition captures `config.flake.modules` in
the outer flake-parts module rather than requesting a downstream registry argument.
The actual private repo was unavailable; consumers must migrate the old
`modules.secrets` exports to
`flakeModules.default` contributions. The separately maintained template is not
a new input or gitlink, and no remote input or lock update is required here.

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

`custom.wallust.settings` is the complete effective TOML configuration, including
shared and provider-specific templates. Defaults are defined per field and merge
through normal module priorities. File generation serializes that value directly;
there is no hidden second merge of defaults during generation.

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

## Shared boot settings

Regular systemd-boot and Lanzaboote integrations both import
`aspects/boot/systemd-boot-settings.nix`. It declares
`custom.system.boot.systemd-boot.settings` with per-field defaults for timeout,
console mode, editor, and default entry. The shared module alone enables neither
bootloader. Native module merging handles individual overrides and whole-setting
`mkForce` replacements; there is no `apply` hook repairing removed defaults.
The regular integration generates `loader.conf` from these settings, while the
secure-boot integration passes the same effective value to Lanzaboote.

## Evaluation-only tests

No builds, activations, or real private repo are needed:

```sh
for suite in core channels extensions desktop-shell aspects boot-settings; do
  nix eval --impure --json --no-write-lock-file --expr "import ./tests/$suite.nix { flake = builtins.getFlake (toString ./.); }"
done
```

These cover native accounts/platforms/assertions, channel selection/laziness,
synthetic native public/private extension merging, desktop provider behavior,
standalone aspect composition with shared contracts, and shared boot defaults
and overrides.
