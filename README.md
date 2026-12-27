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

A [Millennium](https://steambrew.app) plugin that gives the [Steam Enhanced](https://github.com/NVHT/Steam-Enhanced) theme what a theme can’t do alone: save artwork, blur windows and read guides over your game.

## Features

Everything shows up inside the theme. The companion has no window or settings of its own.

<table>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/artwork-light.svg"><img alt="" src="assets/readme/icons/artwork.svg" width="44"></picture></td>
    <td><b>Artwork Browser</b><br>Covers, heroes, logos and icons from <a href="https://www.steamgriddb.com/">SteamGridDB</a>, tried on the game’s own page before you apply one. Icons and animated artwork are saved on your PC, so they show offline too.<br><sub>The picture button beside a game’s controls</sub></td>
  </tr>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/blur-light.svg"><img alt="" src="assets/readme/icons/blur.svg" width="44"></picture></td>
    <td><b>Blurred Windows</b><br>Your desktop, blurred, behind the Steam windows you pick. On Windows, Acrylic shows what’s behind the window and Mica tints it with your wallpaper. On Linux, KDE Plasma and Hyprland draw the blur.<br><sub>Theme Settings → Glass &amp; Art → Window Backdrop</sub></td>
  </tr>
  <tr>
    <td width="68"><picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/icons/guides-light.svg"><img alt="" src="assets/readme/icons/guides.svg" width="44"></picture></td>
    <td><b>Guides and Discussions</b><br>A game’s Steam guides, forums, topics and replies, read and searched over your game.<br><sub><b>Guides</b> and <b>Discussions</b> on the overlay bar</sub></td>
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
    <td><b>Themed Startup</b><br>Steam’s splash in the theme’s look, and dark sign-in and main windows from their first frame.<br><sub>Shows from the next Steam start</sub></td>
  </tr>
</table>

<details>
<summary><b>See Them in Motion</b></summary>
<br>

**Artwork Browser**

<img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/readme/features/artwork.gif" width="100%" alt="The Artwork Browser previews two Witcher 3 backgrounds and applies the campfire scene">

**Blurred Windows**

<img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/readme/features/blur.gif" width="100%" alt="A solid settings window switches to Acrylic blur, then to a wallpaper tint with Mica">

**Guides and Discussions**

<img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/readme/features/guides.gif" width="100%" alt="A player opens a Skellige guide, jumps to Kaer Trolde and switches to Discussions in the overlay">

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
| **Guides and Discussions** | They open in Steam’s own windows |
| **Achievement Groups** | Groups follow Steam’s own sets |
| **Checkout in Your Theme** | Checkout keeps the theme’s default look |
| **Themed Startup** | Steam’s own splash, and its own look until the theme loads |

</details>

## System Requirements

| | Needed |
| --- | --- |
| **OS** | Windows 10 or 11, or Linux. Mica needs Windows 11 22H2 or later. |
| **Blur on Linux** | KDE Plasma or Hyprland with its blur effect on, and Steam’s GPU rendering on |
| **Client** | [Steam desktop client](https://store.steampowered.com/about/) |
| **Loader** | [Millennium](https://steambrew.app), with **theme JavaScript** enabled |
| **Theme** | [Steam Enhanced](https://github.com/NVHT/Steam-Enhanced) 1.9.0 or later, as the active theme |

<details>
<summary><b>Versions Each Feature Needs</b></summary>
<br>

| Feature | Companion | Steam Enhanced |
| --- | --- | --- |
| **Artwork Browser** | 1.2.1 | 1.9.0 |
| **Checkout in Your Theme** | 1.3.0 | 1.9.8 |
| **Blurred chat over a web page** | 1.4.0 | 1.9.13 |
| **Square covers, `.ico` icons, your own icons and WebP pictures** | 1.5.0 | 1.10.0 |
| **Themed Startup** | 1.6.0 | 1.9.0 |
| **Blurred Windows on Linux** | 1.6.0 | 1.10.2 |
| **PNG and JPEG artwork over 4 MiB** | 1.6.1 | 1.9.0 |
| **Artwork of any size** | 1.6.2 | 1.10.4 |

Each number is the oldest version that works. On Steam Enhanced 1.8.8 or older, use [companion 1.1.0](https://github.com/NVHT/Steam-Enhanced-Companion/releases/tag/v1.1.0).

</details>

## Install

1. Download `steam-enhanced-companion.star` from the [latest release](https://github.com/NVHT/Steam-Enhanced-Companion/releases/latest).
2. Put it in Millennium’s plugin folder: `Steam/millennium/plugins/` on Windows, `~/.local/share/millennium/plugins/` on Linux.
3. Turn on **Steam Enhanced Companion** in Millennium’s plugin list and restart Steam.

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
| **Guides and Discussions** | Steam Community, signed out | The guide, game, forum or topic ID, the page number, your search words and your Steam language |
| **Achievement Groups** | [Steam Hunters](https://steamhunters.com/) | The game’s app ID |
| **Blurred Windows** | Nothing | Nothing. It only talks to your desktop. |
| **Checkout in Your Theme** | Nothing | Nothing. It writes your theme settings to a stylesheet on this PC and never reads the checkout page. |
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
<summary><b>Why do Acrylic and Mica look the same?</b></summary>
<br>

Windows’ own materials, and the rounded corners that come with them, need Windows 11 22H2 or later. On older versions every window gets the classic acrylic, whichever material you pick.

</details>

<details>
<summary><b>Why is there no blur on Linux?</b></summary>
<br>

Only KDE Plasma and Hyprland can blur Steam’s windows. On other desktops they stay solid.

1. Turn on the blur effect in your desktop’s own settings. On Hyprland, windows turn see-through without it.
2. Turn on GPU accelerated rendering in web views in Steam’s settings. Steam can’t draw see-through windows without it.
3. Restart Steam after you change **Window Backdrop** or **Blurred Windows** for the main window.

Toasts stay solid on Linux.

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

[Starlight](https://www.npmjs.com/package/@steambrew/starlight), Millennium’s compiler, packs the plugin into one `.star` file. You need Node.js and [LuaJIT](https://luajit.org), which runs the tests first:

```sh
npm install
npm run build
```

The build installs the `.star` into the Millennium it finds and restarts the running plugin. `npm run dev` rebuilds on every change.

<details>
<summary><b>Source and Tests</b></summary>
<br>

The backend is Lua. Each feature’s file defines the global functions the theme calls, marked `---@ffi`. Settings are in `millennium.toml`. `npm install` also writes the Lua editor types that `.luarc.json` reads.

| File | What It Does |
| --- | --- |
| `backend/main.lua` | Loads the plugin, and clears the blur and the checkout settings when it unloads |
| `backend/settings.lua` | Reads Millennium’s own settings, on Windows and Linux |
| `backend/theme.lua` | Registers the active Steam Enhanced window and checks Millennium’s theme and script settings |
| `backend/artwork.lua` | Searches SteamGridDB, lists and downloads artwork, and saves files in the account’s grid folder |
| `backend/window_blur.lua` | `SetBlur`, `SetBlurUntitled` (menus), `SetBlurSized` (the chat over a web page), `HasBackdrops`, `Version` |
| `backend/x11_blur.lua` | The blur on Linux, for KDE Plasma and Hyprland |
| `backend/main_window.lua` | Makes Steam’s main window see-through on Linux |
| `backend/first_frame.lua` | The main and sign-in windows’ colour before the theme loads |
| `backend/splash.lua`, `backend/splash_art.lua` | Steam’s splash in the theme’s look, swapped in and put back |
| `backend/guides.lua` | `GetGuide` |
| `backend/discussions.lua` | `GetDiscussions` |
| `backend/steamhunters.lua` | `GetAchievementGroups` |
| `backend/checkout.lua` | `SetCheckout`: the theme’s settings on Steam’s checkout |
| `backend/community.lua` | The Community page fetch that Guides and Discussions share |
| `backend/web.lua` | The web request and address encoding the files above share |

`npm test` runs every test with LuaJIT, without Steam or network access:

| Command | What It Checks |
| --- | --- |
| `luajit test/discussions.lua` | Discussion URLs |
| `luajit test/first_frame.lua` | The first frame’s colour goes in only for Steam Enhanced |
| `luajit test/main_window.lua` | The main window is made see-through on Linux alone, and only for Steam Enhanced |
| `luajit test/splash.lua` | Splash files are themed, backed up and put back |
| `luajit test/theme.lua` | Theme activation, web answers, artwork requests, downloads, local saves, recovery after a failed write and the checkout settings |
| `luajit test/window_blur.lua` | A blurred window gets its own settings back, and a window closing meanwhile doesn’t stop the blur |
| `luajit test/x11_blur.lua` | The blur on Linux, against a stand-in X server |

</details>

## Credits and License

Artwork comes from [SteamGridDB](https://www.steamgriddb.com/) and the people who share it there. Achievement groups come from [Steam Hunters](https://steamhunters.com/).

Steam Enhanced Companion uses the [MIT License](LICENSE).

---

<p align="center">
  Made by <b>NVHT</b><br>
  <sub>Steam and the Steam logo are trademarks of Valve Corporation. Steam Enhanced Companion is an independent project with no affiliation with or endorsement from Valve.</sub>
</p>
