# cutefish-arch

Arch Linux packaging for the [Cutefish desktop](https://github.com/cutefishos),
built and published by GitHub CI whenever any upstream Cutefish repository
changes.

- **Tracks upstream**: a scheduled workflow resolves the `main` HEAD of every
  upstream `cutefishos/*` repository every day. When anything moves, it builds
  everything from scratch — all components always come from one source
  snapshot, so their ABIs can never drift apart.
- **Publishes a pacman repository**: built packages are attached to a rolling
  GitHub release that works as a real pacman repo, so updates arrive with
  plain `pacman -Syu`.
- **AUR-ready**: `aur/cutefish-desktop-bin/` is regenerated on every build;
  publish it once (see below) and any AUR helper can install it.

## Install

One command (Arch Linux and derivatives — CachyOS, EndeavourOS, Manjaro):

```shell
curl -fsSL https://raw.githubusercontent.com/Madvith-d/cutefish-arch/main/install.sh | sudo bash
```

That adds the `[cutefish]` pacman repository to `/etc/pacman.conf` and
installs the `cutefish-desktop` meta package with everything: toolkit,
framework, compositor, session, file manager, settings, terminal, dock apps
(text editor, video player, calendar, calculator, preview, system monitor),
icons, wallpapers, Qt integration, the xdg desktop portal, the login screen
(`cutefish-dm`, not enabled by default) and `cutefish-computer-use`.

Log out, pick **Cutefish (Wayland)** at your display manager, and log in.
Updates from then on:

```shell
sudo pacman -Syu
```

Individual components can also be installed from the `[cutefish]` repo by
name, e.g. `pacman -S cutefish-compositor`.

## How the CI works

`.github/workflows/build.yml`:

1. **resolve** (daily cron, manual dispatch, or push to `main`): `git
   ls-remote` every upstream repo, compare against `state.json` (the snapshot
   last built). Unchanged and not forced → skip.
2. **build**: an `archlinux:base` container generates a `PKGBUILD` from
   `packaging/PKGBUILD.in` with every component pinned to its resolved commit,
   then runs `makepkg`. Components build in dependency order and install into
   a staging prefix so each one builds against the previous ones' exact
   output — no ABI drift possible. A pacman database is built with `repo-add`.
3. **release**: publishes the packages as a dated release (`<version>` tag)
   and refreshes the rolling `repo` release that `/etc/pacman.conf` points
   at, then commits the new `state.json` and regenerated AUR files.

If a build fails, `state.json` is not updated, so the next scheduled run
retries the new upstream state automatically.

> GitHub disables scheduled workflows after 60 days without repository
> activity. Daily upstream changes keep it alive; if Cutefish ever goes quiet
> for two months, push any commit (or run the workflow manually) to re-enable
> the schedule.

## Publishing to the AUR (one-time)

The AUR package is maintained in this repo, so publishing is one clone and
one push:

```shell
# One-time: create an AUR account at https://aur.archlinux.org, add an SSH
# key to it, then:
git clone ssh://aur@aur.archlinux.org/cutefish-desktop-bin.git
cp -r aur/cutefish-desktop-bin/{PKGBUILD,.SRCINFO} cutefish-desktop-bin/
cd cutefish-desktop-bin
git add PKGBUILD .SRCINFO
git commit -m "init"
git push
```

After that, anyone can install with `yay -S cutefish-desktop-bin`, and updating
the AUR after each CI build is the same copy-commit-push (CI regenerates the
files for you).

## Repository layout

```
packaging/PKGBUILD.in     PKGBUILD template; @COMMIT_*@ placeholders per repo
packaging/gen-pkgbuild.sh fills the template from a state file
scripts/resolve-upstream.sh  resolves upstream HEADs to state JSON
scripts/repos.sh           the tracked repositories, in build order
aur/gen-aur-pkgbuild.sh    regenerates aur/cutefish-desktop-bin from a release
aur/cutefish-desktop-bin/  AUR package (PKGBUILD + .SRCINFO)
install.sh                 the one-line installer
state.json                 upstream commit snapshot of the last successful build
```

## Notes

- Packages are built from upstream `main`; they follow upstream exactly,
  including its breakage. If a build fails, the last good release stays
  installed and the next run retries.
- The `[cutefish]` repo is unsigned (`SigLevel = Never`); packages are
  additionally checksummed in each release's `sha256sums.txt`.
- Currently `x86_64` only.
