<picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/hero/hero-light.png"><img alt="Steam Enhanced Companion" src="assets/readme/hero/hero.png" width="100%"></picture>

<p>
  <a href="#install"><img alt="Install" src="assets/readme/buttons/install.svg" height="48"></a>
  <a href="CHANGELOG.md"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/buttons/changelog-light.svg"><img alt="Changelog" src="assets/readme/buttons/changelog.svg" height="48"></picture></a>
  <a href="https://github.com/NVHT/Steam-Enhanced/issues"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/buttons/issue-light.svg"><img alt="Report an issue" src="assets/readme/buttons/issue.svg" height="48"></picture></a>
</p>

<p>
  <img alt="Platform: Windows and Linux" src="https://img.shields.io/badge/platform-Windows%20%7C%20Linux-98a2ad?style=flat-square&labelColor=171a20">
  <a href="CHANGELOG.md"><img alt="Version" src="https://img.shields.io/github/v/release/NVHT/Steam-Enhanced-Companion?label=version&style=flat-square&labelColor=171a20&color=f0c060"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-98a2ad?style=flat-square&labelColor=171a20"></a>
</p>

A [Millennium](https://steambrew.app) plugin that gives the [Steam Enhanced](https://github.com/NVHT/Steam-Enhanced) theme what a theme can’t do alone: save artwork, blur windows and split achievements by DLC.

## Features

Everything shows up inside the theme. The companion has no window or settings of its own.

<table>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/artwork-light.svg"><img alt="" src="assets/readme/icons/artwork.svg" width="44"></picture></td>
    <td><b>Artwork Browser</b><br>Covers, heroes, logos and icons from <a href="https://www.steamgriddb.com/">SteamGridDB</a>, tried on the game’s own page before you apply one. Icons and animated artwork are saved on your PC, so they show offline too.<br><sub>The picture button beside a game’s controls</sub></td>
  </tr>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/blur-light.svg"><img alt="" src="assets/readme/icons/blur.svg" width="44"></picture></td>
    <td><b>Blurred Windows</b><br>Your desktop, blurred, behind the Steam windows you pick. On Windows, Acrylic shows what’s behind the window and Mica tints it with your wallpaper. On Linux, KDE Plasma and Hyprland draw the blur. Translucent skips the blur and works on Windows and any Linux desktop. On Windows, a window keeps its blur while you open a menu from it.<br><sub>Theme Settings → Glass &amp; Art → Window Backdrop</sub></td>
  </tr>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/groups-light.svg"><img alt="" src="assets/readme/icons/groups.svg" width="44"></picture></td>
    <td><b>Achievement Groups</b><br>A game’s achievements split into the base game and each DLC, with a count and progress for each. The groups come from <a href="https://steamhunters.com/">Steam Hunters</a>.<br><sub>Theme Settings → Game Page → Group Achievements → Game and DLC</sub></td>
  </tr>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/checkout-light.svg"><img alt="" src="assets/readme/icons/checkout.svg" width="44"></picture></td>
    <td><b>Checkout in Your Theme</b><br>Steam’s checkout page in your colours, font, corners and page width.<br><sub>Follows Theme Settings by itself</sub></td>
  </tr>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/startup-light.svg"><img alt="" src="assets/readme/icons/startup.svg" width="44"></picture></td>
    <td><b>Themed Startup</b><br>Steam’s splash in the theme’s look, and dark sign-in, main and Friends windows from their first frame. Reloading the interface doesn’t open the Friends window by itself.<br><sub>Shows from the next Steam start</sub></td>
  </tr>
</table>

<details>
<summary><b>See Them in Motion</b></summary>
<br>

**Artwork Browser**

<img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/readme/features/artwork.gif" width="100%" alt="The Artwork Browser previews two Witcher 3 backgrounds and applies the campfire scene">

**Blurred Windows**

<img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/readme/features/blur.gif" width="100%" alt="A solid settings window switches to Acrylic blur, then to a wallpaper tint with Mica">

**Achievement Groups**

<img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/readme/features/groups.gif" width="100%" alt="The Witcher 3 achievements split into the base game, Hearts of Stone and Blood and Wine, each with its own progress bar">

</details>

<details>
<summary><b>What the Theme Does Without It</b></summary>
<br>

The theme works without the companion. Only these parts change:

| Feature | Without the Companion |
| --- | --- |
| **Artwork Browser** | Not available |
| **Blurred Windows** | Windows stay solid |
| **Achievement Groups** | Groups follow Steam’s own sets |
| **Checkout in Your Theme** | Checkout keeps the theme’s default look |
| **Themed Startup** | Steam’s own splash, and its own look until the theme loads |

</details>

## System Requirements

| | Needed |
| --- | --- |
| **OS** | Windows 10 or 11, or Linux. Mica needs Windows 11 22H2 or later. |
| **Blur on Linux** | KDE Plasma or Hyprland with its blur effect on, and Steam’s GPU rendering on. Translucent needs only the GPU rendering. |
| **Client** | [Steam desktop client](https://store.steampowered.com/about/) |
| **Loader** | [Millennium](https://steambrew.app), with **theme JavaScript** enabled |
| **Theme** | [Steam Enhanced](https://github.com/NVHT/Steam-Enhanced), as the active theme |

## Install

1. Download `steam-enhanced-companion.star` from the [latest release](https://github.com/NVHT/Steam-Enhanced-Companion/releases/latest).
2. Put it in Millennium’s plugin folder: `Steam/millennium/plugins/` on Windows, `~/.local/share/millennium/plugins/` on Linux.
3. Turn on **Steam Enhanced Companion** in Millennium’s plugin list and restart Steam.

<a name="updates"></a>

## Update

The companion looks for a new version once a day while Steam Enhanced is active. It downloads nothing until you ask.

1. Open **Updates** in Millennium’s settings and select **Check for Updates**.
2. Select **Download** beside Steam Enhanced Companion.
3. Select **Reload**, or **Restart Steam** if it asks for that instead.

Before it installs a version, the companion checks the file’s size, its SHA-256 and the publisher’s signature. To stop the daily check, turn off Millennium’s own check for plugin and theme updates. **Check for Updates** still works.

<a name="artwork"></a>

## Set Up the Artwork Browser

1. Open a game in your Library and select **Artwork Browser** beside its controls.
2. Paste your [SteamGridDB API key](https://www.steamgriddb.com/profile/preferences/api) and select **Save**. You do this once for each Steam account.
3. Pick **Portrait**, **Wide**, **Hero**, **Logo** or **Icon**, then a picture to try it on the page.
4. Select **Apply** to keep it or **Put Back** to restore what was there.

To undo applied artwork later, open the browser again and select **Use Steam Display** or **Clear Custom Artwork**, whichever it offers. **Use Steam Display** hides the theme’s copy and leaves its file on disk.

<details>
<summary><b>Where Artwork Is Saved</b></summary>
<br>

| Artwork | Saved As | Limit |
| --- | --- | --- |
| **PNG or JPEG covers, heroes and logos** | Steam’s custom artwork. If Steam can’t confirm the change, the companion writes the file itself. | None, or 8 MiB for your own |
| **Icons** | A PNG copy for Steam Enhanced, such as `730_se_icon.png` | None, or 8 MiB for your own |
| **WebP pictures** | A copy for Steam Enhanced with every frame, such as `730_se_hero.webp` | None, or 8 MiB for your own |

The companion writes to `Steam/userdata/<account ID>/config/grid/`. The `_se_` names keep the theme’s copies apart from Steam’s artwork.

</details>

## Privacy

The companion never sends your Steam sign-in. Each feature contacts only the site it needs:

| Feature | Contacts | What It Sends |
| --- | --- | --- |
| **Artwork Browser** | [SteamGridDB](https://www.steamgriddb.com/) | Your API key with the game’s app ID, or the name you search for. Image downloads go without the key. |
| **Achievement Groups** | [Steam Hunters](https://steamhunters.com/) | The game’s app ID |
| **Blurred Windows** | Nothing | Nothing. It only talks to your desktop. |
| **Checkout in Your Theme** | Nothing | Nothing. It writes your theme settings to a stylesheet on this PC and never reads the checkout page. |
| **Updates** | [GitHub](https://github.com/NVHT/Steam-Enhanced-Companion/releases) | A request for the latest release, and for its `.star` when you select **Download**. Nothing about you or your account. |
| **Themed Startup** | Nothing | Nothing. It swaps two of Steam’s splash pictures on this PC and keeps the originals. |

Your SteamGridDB key stays in Steam’s local browser storage on this PC, separately for each Steam account. To forget it, select **API Key → Remove** in the Artwork Browser.

## Questions

<details>
<summary><b>Why did nothing change after I turned it on?</b></summary>
<br>

The companion answers only while Steam Enhanced is the active theme and its JavaScript is on.

1. Check both in Millennium’s settings.
2. Press <kbd>Ctrl</kbd>+<kbd>R</kbd> to reload the interface.
3. Turn on [Blurred Windows and Achievement Groups](#features) in **Theme Settings**. Both start off.

</details>

<details>
<summary><b>Why did the blur go away?</b></summary>
<br>

The blur goes whenever the plugin restarts, such as after an update or when you turn it off and on. Checkout loses your theme settings the same way. Press <kbd>Ctrl</kbd>+<kbd>R</kbd> to bring both back.

</details>

<details>
<summary><b>Why does a window flash grey when I open a menu?</b></summary>
<br>

A menu takes the focus, and Windows fades the blur of the window behind it. Companion 1.6.5 with Steam Enhanced 1.10.9 stops that. Update both, then restart Steam.

</details>

<details>
<summary><b>Why do Acrylic and Mica look the same?</b></summary>
<br>

Windows’ own materials, and the rounded corners that come with them, need Windows 11 22H2 or later. On older versions every window gets the classic acrylic, whichever material you pick.

</details>

<details>
<summary><b>Why is text hard to read with Translucent?</b></summary>
<br>

Nothing blurs or dims your desktop behind the window. Pick a stronger **Tint** under **Material**: Light is the default, and None leaves the window fully clear.

</details>

<details>
<summary><b>Why is there no blur on Linux?</b></summary>
<br>

Only KDE Plasma and Hyprland can blur Steam’s windows for Acrylic. On other desktops, such as GNOME, pick **Translucent** under **Material**: windows turn see-through, and an extension such as Blur my Shell may be able to blur what’s behind them.

1. On KDE Plasma or Hyprland, turn on the blur effect in your desktop’s own settings. On Hyprland, windows turn see-through without it.
2. Turn on GPU accelerated rendering in web views in Steam’s settings. Steam can’t draw see-through windows without it.
3. Restart Steam after you change **Window Backdrop** or **Blurred Windows** for the main window.

Toasts stay solid on Linux.

</details>

<details>
<summary><b>Why can’t I download an update from Millennium’s settings?</b></summary>
<br>

**Open in Browser** shows instead of **Download** when the installed version has no updater, or when the new release has no signature the companion can check. Download the `.star` from the [latest release](https://github.com/NVHT/Steam-Enhanced-Companion/releases/latest), replace the old file and restart Steam.

If **Update Failed** shows, the version you have keeps running. Select **Try Again**. On Linux, the signature check needs OpenSSL 3 or 1.1.

</details>

<details>
<summary><b>How do I go back to the version before an update?</b></summary>
<br>

The companion keeps the version it replaced as `steam-enhanced-companion.star.previous` in Millennium’s plugin folder. Close Steam, delete `steam-enhanced-companion.star` and remove `.previous` from the other file’s name.

</details>

<details>
<summary><b>Why does checkout still show my old colours?</b></summary>
<br>

An open checkout page keeps the settings it loaded with. Reload it to see your changes.

</details>

<details>
<summary><b>Why is my old artwork still loading from SteamGridDB?</b></summary>
<br>

Steam Enhanced saves previously linked icons and WebP files on your PC when it starts. If a download fails, it keeps the link and tries again on a later launch. You can also pick the image again and select **Apply** while online.

</details>

<details>
<summary><b>What happens if I remove it?</b></summary>
<br>

Windows lose their blur, checkout goes back to the default look and the theme goes back to what it does [without the companion](#features). Artwork you’ve saved stays on disk.

Turn the plugin off before you delete it, so it can put Steam’s own splash back. If you delete it first, the themed splash stays until Steam updates those files.

</details>

## Build

[Starlight](https://www.npmjs.com/package/@steambrew/starlight), Millennium’s compiler, packs the plugin into one `.star` file. Install Node.js, then run the following commands from the plugin folder.

```sh
npm install
npm run build
```

The build installs the `.star` into the Millennium it finds and restarts the running plugin. `npm run dev` rebuilds on every change.

<details>
<summary><b>Source</b></summary>
<br>

Millennium loads `backend/main.lua` and the Lua modules under `backend/` listed by `millennium.toml`. The theme calls global functions marked `---@ffi`. Use dotted module names such as `require("artwork.downloads")` for files in subfolders. `npm install` writes the Lua editor types that `.luarc.json` reads.

| File | What It Does |
| --- | --- |
| `backend/main.lua` | Registers the theme window, combines startup patches and runs plugin load and unload hooks |
| `backend/core/settings.lua`, `backend/core/theme.lua` | Read Millennium’s settings and check which theme and window are active |
| `backend/core/replace.lua` | Verifies a temporary copy before replacing artwork or splash files |
| `backend/core/web.lua` | Encodes URLs and sets the timeout for API requests |
| `backend/artwork/catalog.lua` | Searches SteamGridDB and filters artwork by slot, format and tags |
| `backend/artwork/downloads.lua` | Downloads pictures in one request or in parts and clears temporary files |
| `backend/artwork/storage.lua` | Validates pictures and saves them in the account’s grid folder |
| `backend/blur/api.lua` | Handles the theme’s blur calls and selects the desktop implementation |
| `backend/blur/windows.lua` | Applies Acrylic, Mica and Translucent on Windows and restores each window’s settings |
| `backend/blur/x11.lua` | Handles KDE Plasma and Hyprland blur and see-through windows on Linux |
| `backend/startup/first_frame.lua` | Colours windows before the theme loads and prevents Friends opening on its own during a reload |
| `backend/startup/main_window.lua` | Makes Steam’s main window see-through on Linux |
| `backend/startup/splash.lua`, `backend/startup/splash_art.lua` | Apply the themed splash and restore Steam’s originals |
| `backend/updates/api.lua` | `CheckCompanionUpdate` and `InstallCompanionUpdate`, and the daily check |
| `backend/updates/release.lua` | Reads the latest GitHub release, downloads its package and checks it |
| `backend/updates/install.lua` | Backs up the installed package and replaces it with the checked one |
| `backend/updates/crypto.lua`, `backend/updates/publisher.lua` | SHA-256 and signature checks on Windows and Linux, and the publisher’s public key |
| `backend/web/checkout.lua` | Writes the theme’s checkout settings for `SetCheckout` |
| `backend/web/steamhunters.lua` | Fetches achievement groups for `GetAchievementGroups` |

</details>

## Credits and License

Artwork comes from [SteamGridDB](https://www.steamgriddb.com/) and the people who share it there. Achievement groups come from [Steam Hunters](https://steamhunters.com/).

Steam Enhanced Companion uses the [MIT License](LICENSE).

---

<p align="center">
  Made by <b>NVHT</b><br>
  <sub>Steam and the Steam logo are trademarks of Valve Corporation. Steam Enhanced Companion is an independent project with no affiliation with or endorsement from Valve.</sub>
</p>
