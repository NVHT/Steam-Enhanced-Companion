<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/main/assets/logo-light.png">
    <img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/main/assets/logo.png" alt="" width="96">
  </picture>
</p>

<h1 align="center">Steam Enhanced Companion</h1>

<p align="center">
  <b>What the theme can't do from inside Steam's pages.</b><br>
  <sub>A Millennium plugin for the <a href="https://github.com/NVHT/Steam-Enhanced">Steam Enhanced</a> theme: blurred windows, Steam guides and discussions in the overlay, and achievements grouped by DLC.</sub>
</p>

<p align="center">
  <a href="https://steambrew.app"><img alt="Millennium plugin" src="https://img.shields.io/badge/Millennium-plugin-7cc4ff?style=for-the-badge&labelColor=171a20"></a>
  <a href="CHANGELOG.md"><img alt="Version 1.1.0" src="https://img.shields.io/badge/version-1.1.0-f0c060?style=for-the-badge&labelColor=171a20"></a>
  <img alt="Platform: Windows" src="https://img.shields.io/badge/platform-Windows-98a2ad?style=for-the-badge&labelColor=171a20">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-98a2ad?style=for-the-badge&labelColor=171a20"></a>
</p>

<p align="center">
  <a href="#features">Features</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#install">Install</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#privacy">Privacy</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#questions">Questions</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#build">Build</a>
</p>

<br>

A theme runs inside Steam's pages, so a few things are out of its reach: it can't ask Windows for a blurred window, and it can't read Steam Community pages or other sites from Steam's own windows. The companion does these for it.

<table>
  <tr>
    <td width="33%" valign="top">
      <b>Asked for by the theme</b><br>
      <sub>It does nothing on its own. Each feature is a setting in the theme, and the theme calls the companion only for what you turn on.</sub>
    </td>
    <td width="33%" valign="top">
      <b>Optional</b><br>
      <sub>Without it the theme still works: windows stay solid, Guides and Discussions open Steam's own windows, and achievements group by Steam's own sets.</sub>
    </td>
    <td width="33%" valign="top">
      <b>Leaves no trace</b><br>
      <sub>Turn it off or remove it, and every window it changed goes back as it was.</sub>
    </td>
  </tr>
</table>

<br>

<a name="features"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-features-light.svg">
  <img alt="Features" src="assets/readme/h-features.svg" width="100%">
</picture>

<table>
  <tr>
    <td width="33%" valign="top">
      <h3>Blurred windows</h3>
      <sub>The desktop shows, blurred, behind the Steam windows you pick: the main window, Friends and chat, settings and dialogs, menus, toasts. <b>Material</b> picks Acrylic or Mica, your wallpaper tinted. Windows 11 22H2 and later use Windows' own materials and round the corners; older versions get the classic acrylic.</sub>
    </td>
    <td width="33%" valign="top">
      <h3>Guides in the overlay</h3>
      <sub>A game's Steam guides, read in the theme's Guides card without leaving the game.</sub>
    </td>
    <td width="33%" valign="top">
      <h3>Discussions in the overlay</h3>
      <sub>A game's forums, topics, replies and search, in the theme's Discussions card.</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h3>Achievement groups</h3>
      <sub>A game's Achievements page grouped by the base game and each DLC, with each group's count and progress. The groups come from <a href="https://steamhunters.com/">Steam Hunters</a>.</sub>
    </td>
    <td width="33%" valign="top"></td>
    <td width="33%" valign="top"></td>
  </tr>
</table>

In the theme's settings, blurred windows come on with **Appearance → Window backdrop → Desktop**; then choose the windows under **Blurred windows** and the **Material**. The overlay cards use the companion as soon as it's on, and so does **Library → Group achievements → Game and DLC**.

<br>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-install-light.svg">
  <img alt="Install" src="assets/readme/h-install.svg" width="100%">
</picture>

> [!IMPORTANT]
> **You need** the [Steam](https://store.steampowered.com/about/) desktop client on Windows 10 or 11, [Millennium](https://steambrew.app) and the [Steam Enhanced](https://github.com/NVHT/Steam-Enhanced) theme.

1. Download `steam-enhanced-companion.star` from the [latest release](https://github.com/NVHT/Steam-Enhanced-Companion/releases/latest).
2. Put it in `Steam/millennium/plugins/`.
3. Turn on **Steam Enhanced Companion** in Millennium's plugin list and restart Steam.

What each version changed is in the [changelog](CHANGELOG.md).

<br>

<a name="privacy"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-privacy-light.svg">
  <img alt="Privacy" src="assets/readme/h-privacy.svg" width="100%">
</picture>

Guides and Discussions read Steam Community pages signed out. Only the guide or game id, the page number, your search words and your Steam language are sent, never anything that signs you in. Grouped achievements ask [Steam Hunters](https://steamhunters.com/) for a game's base game and DLC groups, sending only the game's id. Blurred windows talk to Windows alone.

<br>

<a name="questions"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-questions-light.svg">
  <img alt="Questions" src="assets/readme/h-questions.svg" width="100%">
</picture>

<details>
<summary><b>The blur went away</b></summary>
<br>

The blur goes whenever the plugin restarts: after an update, a build, or turning it off and on. Press <kbd>Ctrl</kbd>+<kbd>R</kbd> to reload Steam's UI and the theme asks for it again.

</details>

<details>
<summary><b>Acrylic and Mica look the same</b></summary>
<br>

Windows' own materials need Windows 11 22H2 or later. On older versions every window gets the classic acrylic, whichever material is picked.

</details>

<br>

<a name="build"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-build-light.svg">
  <img alt="Build" src="assets/readme/h-build.svg" width="100%">
</picture>

[Starlight](https://www.npmjs.com/package/@steambrew/starlight), Millennium's compiler, packs the plugin into one `.star` file. With Node.js:

```sh
npm install
npm run build
```

The build installs the `.star` into the Millennium it finds and restarts the running plugin. `npm run dev` rebuilds and restarts on every change. Settings are in `millennium.toml`; `npm install` also writes the Lua editor types that `.luarc.json` reads.

The backend is Lua. Each feature's file defines the global functions the theme calls, marked `---@ffi`:

| File | Does |
| --- | --- |
| `backend/main.lua` | Loads the plugin; clears the blur as it unloads |
| `backend/window_blur.lua` | `SetBlur`, `SetBlurUntitled` (menus), `HasBackdrops`, `Version` |
| `backend/guides.lua` | `GetGuide` |
| `backend/discussions.lua` | `GetDiscussions` |
| `backend/steamhunters.lua` | `GetAchievementGroups` |
| `backend/community.lua` | The Community page fetch Guides and Discussions share |

`test/discussions.lua` checks the Discussions card's page addresses: `lua test/discussions.lua` from this folder, with any Lua.

<br>

---

<p align="center">
  Made by <b>NVHT</b> · <a href="LICENSE">MIT License</a><br>
  <sub>Steam and the Steam logo are trademarks of Valve Corporation; Steam Enhanced Companion is an independent project, not affiliated with or endorsed by Valve.</sub>
</p>
