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
aspect's entry point; single-file aspects stay single files.

## Finding configuration

Profiles stay separate from implementations. Both class definitions of a desktop
profile live together, but selecting the NixOS profile still does **not** select
its Home Manager counterpart.

```text
profiles/
  desktops/desktop-mango.nix             # paired NixOS and HM import lists
  desktops/{desktop,desktop-darwin}.nix
  development/development.nix            # Podman and Docker variants
  shell/shell-{maroun,root}.nix
  base/{nixos-common,nixos-laptop,home-base,home-wsl}.nix
aspects/
  desktops/mango/                        # implementations, wrapper, bindings
  desktops/{desktop-default-session,duxshell}/
  desktops/{wayland,xdg-portals}.nix      # shared capabilities, portal policy
  desktop-apps/                         # app-named files and asset directories
  appearance/                          # fonts, theme, Wallust
  shell/                               # shells, mvim, Yazi, tmux, workmux
  system/                              # Nix, boot, accounts, shared contracts
  hardware/                            # input, audio, Bluetooth, device fixes
  network/                             # networking, discovery, SSH
  development/                         # containers, virtualization, Ollama
outputs/
  {ares,lyra,nova,vega,zeus}.nix        # complete inline system + user choices
  <host>/<host>-overrides.nix         # system settings and accounts
  <host>/<host>-<user>-overrides.nix  # user settings, only when needed
  <host>/<host>-disks.nix              # NixOS only
  <host>/<hardware>/                  # literal hardware implementations
```

Examples:

| Question | File |
| --- | --- |
| What does the Mango desktop include? | `profiles/desktops/desktop-mango.nix` |
| What does Nova select, including every user? | `outputs/nova.nix` |
| Where is the desktop shell configured? | `aspects/desktops/duxshell/` |
| What are Nova Maroun's home overrides? | `outputs/nova/nova-maroun-overrides.nix` |
| Where are Mango's module registrations? | `aspects/desktops/mango/mango.nix` |
| Mango package and installation? | `aspects/desktops/mango/mango.nix` (upstream wrapper) |
| Mango keybindings? | `aspects/desktops/mango/mango-bindings.nix` |
| KDE Connect system and user integration? | `aspects/desktop-apps/kdeconnect.nix` |
| Logitech G502 receiver sleep fix? | `aspects/hardware/logitech-g502-wakeup.nix` |

Use full-path filename search from the repo root: mvim `Space f f` (or
`Space f g` for tracked files); Yazi `z` for fuzzy jumping or `s` for filename
search via fd. Feature-qualified implementation basenames also work in pickers
that emphasize only filenames. Mango has a feature-named registry
entry points, so filename search and module-definition jumps reach the same
recognizable file. Other directories retain `default.nix` entry points.
Plain downstream files hold substantial implementations and shared declarations.
Registry names remain independent of file paths; use those names for reusable
aspects and profiles so public/private contributions continue to merge.

Open an output to see its complete authored system and user composition inline.
Profiles are the only shared composition boundary: follow them to inspect a
reusable selection, or follow aspects to inspect implementation. System and user
profile/aspect imports, hostname, and state versions stay inline. System settings
and accounts live in `<host>-overrides.nix`; home settings live in
`<host>-<user>-overrides.nix`, imported directly by that user. Overrides contain
settings, not hidden composition. Do not create empty per-user override files.
Hardware and disks remain visible literal imports.

With `flake-nav.nvim` enabled in mvim, use `gd`/`gr` on registry imports. For
example, `homeManager.mango-apps` in `profiles/desktops/desktop-mango.nix` leads to
`aspects/desktops/mango/mango.nix`, which selects the wrapped package and its
shipped systemd target. The output's `profile-desktop-mango` import leads to that explicit
profile. Use `:FlakeNav info` to inspect the index
and `:FlakeNav reindex` to refresh it after layout changes. The plugin complements
nixd's evaluated option schemas; it does not replace nixd or require another
composition layer. Editor packaging/activation remains owned by `~/.nvim-maroun`;
this change does not update the `nvim-maroun` lock.

### Host-aware nixd

The editor configuration is owned by `~/.nvim-maroun`, not this flake. This
flake already exports debug options (`debug = true`). For a matched host,
nixd can use `host.options`, `host.pkgs`, `debug.options`, and
`allSystems.${host.pkgs.stdenv.hostPlatform.system}.options`.

The locked nixpkgs also exposes the **actual embedded user's** option schema:

```nix
let
  flake = builtins.getFlake "/absolute/path/to/this/worktree";
  host = flake.nixosConfigurations.nova; # or darwinConfigurations.<host>
  users = host.pkgs.lib.modules.mapAttrsOfSubmodule
    (_name: { opt, ... }: opt)
    host.options.home-manager.users;
in
  users.maroun
```

Generic `home-manager.users.type.getSubOptions []` misses user-specific custom
options. This repository does not currently export standalone
`homeConfigurations`. Option completion does not make registry references such
as `home.mango-apps` reliable implementation jumps; nested downstream definitions
inside `flake.modules` also have limitations. Path-backed downstream modules
provide a better option-editing context. Evaluated declarations can point into
the Nix store rather than the editable checkout.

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
example, Wallust composition captures its dependencies outside `wallust-home.nix`, while
the implementation and its option declarations remain in that imported file.
Simple aspects keep nested family definitions in one file. Dux's repeated HM
implementation lives in `aspects/desktops/duxshell/duxshell-home.nix`.
Each Linux output selects the complete Mango profile explicitly on both sides.

Concrete host/user composition is not exported through `flake.modules`.
Public and private definitions of the same reusable aspect or profile are still
combined by the native deferred-module registry into an imports list. Private
host/user contributions use explicit optional input exports (see below).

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

Concrete outputs contain their modules directly, for example:

```nix
flake.nixosConfigurations.nova = config.flake.lib.core.mkNixosOutput {
  system = "x86_64-linux";
  modules = [
    {
      imports = [
        modules.nixos.profile-common
        modules.nixos.homeManager
        ./nova/nova-overrides.nix
        # Other explicit profiles, aspects, hardware, and private imports...
      ];
      networking.hostName = "nova";
      system.stateVersion = "26.11";
      # Every user's composition stays here; accounts/settings are in overrides.
    }
  ];
};
```

`mkHomeOutput` additionally takes `user` and optional `homeDirectory`. It sets
native HM account defaults: `/root`, `/Users/<user>` on Darwin, or `/home/<user>`
on Linux. Explicit directories and native HM module overrides are supported.
WSL is simply the explicit `profile-wsl` HM profile importing `wslu`.

## Identity and embedded Home Manager

Output attribute names and module names do not set host/account identity.
Systems own `networking.hostName` and `users.users`; HM owns `home.username`
and `home.homeDirectory`. Use `pkgs.stdenv.hostPlatform` for platform facts.
There is no separate target/persona model or custom helper library.

Each output explicitly imports the `homeManager` integration and contains every
user's composition. In `outputs/nova.nix`, the outer module captures
`modules = config.flake.modules`; inside the constructor's system module:

```nix
home-manager.users = {
  maroun = {
    imports = [
      modules.homeManager.profile-shell-maroun
      modules.homeManager.profile-desktop-mango
      modules.homeManager.sops
      ./nova/nova-maroun-overrides.nix
      (inputs.secrets.homeManagerModules.nova-maroun or { })
    ];
    home.stateVersion = "26.11";
  };
  root = {
    imports = [
      modules.homeManager.profile-shell-root
      (inputs.secrets.homeManagerModules.nova-root or { })
    ];
    home.stateVersion = "26.11";
  };
};
```

System account declarations are in `outputs/nova/nova-overrides.nix`.
Maroun's Dux layout/theming settings are in
`outputs/nova/nova-maroun-overrides.nix`; root has no settings-only override file.
Other system modules can still contribute to those same HM users through normal
native module merging. Outputs without HM simply omit the integration and user
composition. No user key or output identity is rediscovered during evaluation.

`aspects/system/home-manager.nix` owns upstream HM integration, shared `inputs`,
`channels`, and the centralized system account-home fallback.
Explicit nonstandard account homes remain authoritative. Direct path imports
preserve native module deduplication without currying or manual module keys.

Hardware and disks remain host-local, for example
`outputs/ares/ares-disks.nix` and `outputs/ares/l5p-16ach6h/`.

## Optional secrets

The optional secrets input contributes an outer flake-parts module, explicitly
imported alongside this repository's architecture modules:

```nix
(inputs.secrets.flakeModules.default or { })
```

An absent export, including the currently locked older remote stub, is a safe
no-op. A private flake extends shared profiles through that module and exports
host/user implementations directly:

```nix
outputs = inputs: {
  flakeModules.default = {
    flake.modules = {
      nixos.profile-common = ./nixos/common.nix;
      homeManager.profile-base = ./home/common.nix;
    };
  };
  nixosModules.nova = ./nixos/nova.nix;
  darwinModules.lyra = ./darwin/lyra.nix;
  homeManagerModules.nova-root = ./home/nova-root.nix;
  homeManagerModules.lyra-mdeeb = ./home/lyra-mdeeb.nix;
};
```

Shared private behavior extends meaningful public profiles, rather than a
family/system lookup hierarchy. Platform-specific behavior belongs in explicit
native modules using native platform facts. Normal module priorities and merging
apply; there is no automatic specificity order. Do not import a node into itself
or read evaluated outputs to construct imports.

Every optional private import is visible at its use site:
`inputs.secrets.nixosModules.<host>`, `darwinModules.<host>`, or
`homeManagerModules.<host>-<user>`, each with `or { }`. System modules may still
contribute directly to embedded HM users through normal native merging.

**Migration from named host/user nodes:** move private
`flake.modules.nixos.<host>` contributions to `nixosModules.<host>`,
`flake.modules.darwin.lyra` to `darwinModules.lyra`, and host-specific
`flake.modules.homeManager.<host>-<user>` contributions to
`homeManagerModules.<host>-<user>`. Leave shared profile contributions unchanged.
Outputs reject the removed registry names with a migration message rather than
silently dropping private settings.

Consumers that previously imported public host/user registry nodes must also
migrate: extract reusable selections into `profiles/`, or use the evaluated
output's native `extendModules { modules = [ ... ]; }` for a whole-system
variant. Private input exports contain only private additions, not the public
host graph. There are deliberately no compatibility composition aliases.

Private downstream modules receive native arguments plus `inputs` and `channels`,
just like public modules. Private composition captures `config.flake.modules` in
the outer flake-parts module rather than requesting a downstream registry argument.
The actual private repo was unavailable; the synthetic extension suite verifies
the new contract, optional exports, native overrides, host isolation, and rejection
of all removed host/user registry names. Older `modules.secrets` exports must also
migrate to the native exports above. No remote input or lock update is required
here, and no separately maintained private template is modified.

## Mango and Dux desktop

All four Linux hosts prefer Mango and explicitly select Dux through their desktop
profiles. There is no shell-provider option or provider-to-session registry.
Dux supplies the bar, launcher, notifications, clipboard, wallpaper, OSD and power
controls. It uses the canonical `packages.<system>.dux-shell`
export, always sourced from the locked `unstable-small` channel, independent of
each host's main channel. Quickshell comes from the same package set. The
`duxshell` input supplies only matching 2.0 module and plugin sources.
Services start only for `mango-session.target`.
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
Kitty, Neovim, Zellij, and Dux. Initial
palette generation uses `custom.theme.colorscheme`; application aspects still
own their settings and consume those generated files.

`custom.wallust.settings` is the complete effective TOML configuration, including
shared and Dux templates. Defaults are defined per field and merge
through normal module priorities. File generation serializes that value directly;
there is no hidden second merge of defaults during generation.

`Super+A` launches applications, `Super+Q` closes the active window once, and
`Super+D` is unbound in Mango. Nix owns compositor configuration: do
not run `dms setup` against the generated Mango wrapper. Dux does not change the
greeter, preferred compositor, or idle/lid/suspend policy.

The wrapped `mango` binary is the login entry point. Mango
itself sets its desktop identity, imports the live environment, starts its shipped
`mango-session.target`, and stops the graphical session and clears activation
variables on exit. The pinned nix-wrapper-modules Mango wrapper and its systemd
`.install` integration handle package and target registration.
There is no local Mango version override or desktop-file rewrite.
There is no custom launcher, activation script, lock or lifecycle target.
This assumes one graphical session per user.
Keyboard layouts retain `us,ara,de` with Super+Space;
the monitor override remains Mango's `~/.config/mango/monitors-local.conf`.
Existing Hyprland monitor Lua files are not translated automatically. Common
Anydesk/JetBrains rules are translated where Mango supports them; decoration,
animation and tiled-window centering follow Mango rather than imitating Hyprland.

Mango's packaged `mango-portals.conf` owns GTK fallback, wlr screenshot/screencast
routing and `Inhibit=none`, without selecting a keyring backend.
`aspects/desktops/xdg-portals.nix` installs the portal backends; the NixOS Mango
adapter registers its packaged preferences. The HM desktop profile does not select
portal ownership. When HM should manage portals, whether embedded or standalone,
add this to the user composition alongside the Mango profile:

```nix
{ config, ... }: {
  imports = [ modules.homeManager.xdg-portals ];
  xdg.portal.configPackages = [ config.wrappers.mangowc.wrapper ];
}
```

Otherwise the host owns portal integration.
HM-managed portals still require a host with working PipeWire and graphical support.
Plasma and Sway keep their own policies. Greetd remains an explicitly selected
system aspect, not part of the home application collection.

Waybar scripts had no independent repository consumers; audio/brightness and
network/Bluetooth controls move to Dux rather than retaining orphan bar helpers.
NetworkManager, Bluetooth/Blueman, PipeWire, general desktop tools and shared
appearance remain unchanged.

### Runtime acceptance (not satisfied by evaluation)

Before deploying, test login/logout, abnormal compositor exit, a second login,
Dux startup/cleanup, launcher/notifications, clipboard, volume/microphone,
brightness, network/Bluetooth controls, screenshot bindings, file dialogs,
browser screen sharing, monitor overrides, layout switching, lock/unlock and
power actions. Check `systemctl --user status mango-session.target dms.service`
inside the session; after logout neither should remain active.
Do not treat successful package builds as proof of hardware or portal behavior.

## Consumer-owned system contracts

Aspects import the contracts they consume; hosts and broad profiles need not
pre-import them. The path-backed NixOS modules are
`aspects/system/primary-user/nixos.nix` and
`aspects/desktops/desktop-default-session/nixos.nix`. Their sibling `default.nix` files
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
`aspects/system/boot/systemd-boot-settings.nix`. It declares
`custom.system.boot.systemd-boot.settings` with per-field defaults for timeout,
console mode, editor, and default entry. The shared module alone enables neither
bootloader. Native module merging handles individual overrides and whole-setting
`mkForce` replacements; there is no `apply` hook repairing removed defaults.
The regular integration generates `loader.conf` from these settings, while the
secure-boot integration passes the same effective value to Lanzaboote.

## Evaluation-only tests

No builds, activations, or real private repo are needed:

```sh
for suite in core channels extensions desktop aspects boot-settings navigation; do
  nix eval --impure --json --no-write-lock-file --expr "import ./tests/$suite.nix { flake = builtins.getFlake (toString ./.); }"
done
```

These cover native accounts/platforms/assertions, channel selection/laziness,
synthetic native public/private extension merging, desktop provider behavior,
standalone aspect composition with shared contracts, shared boot defaults
and overrides, and navigation/consolidation regressions (including the actual
per-user embedded Home Manager schemas used by nixd).
