<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/logo-light.png">
    <img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/logo.png" alt="" width="96">
  </picture>
</p>

<h1 align="center">Steam Enhanced Companion</h1>

<p align="center">
  <b>The parts of Steam Enhanced a theme can't do alone.</b><br>
  <sub>A Millennium plugin for the <a href="https://github.com/NVHT/Steam-Enhanced">Steam Enhanced</a> theme on Windows.</sub>
</p>

<p align="center">
  <a href="https://steambrew.app"><img alt="Millennium plugin" src="https://img.shields.io/badge/Millennium-plugin-7cc4ff?style=for-the-badge&labelColor=171a20"></a>
  <img alt="Platform: Windows" src="https://img.shields.io/badge/platform-Windows-98a2ad?style=for-the-badge&labelColor=171a20">
  <a href="CHANGELOG.md"><img alt="Version" src="https://img.shields.io/github/v/release/NVHT/Steam-Enhanced-Companion?label=version&style=for-the-badge&labelColor=171a20&color=f0c060"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-98a2ad?style=for-the-badge&labelColor=171a20"></a>
</p>

<p align="center">
  <a href="#features">Features</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#install">Install</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#artwork">Artwork Browser</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#privacy">Privacy</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#questions">Questions</a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="#build">Build</a>
</p>

<br>

<a name="features"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-features-light.svg">
  <img alt="Features" src="assets/readme/h-features.svg" width="100%">
</picture>

Everything shows up inside the theme. The companion has no window or settings of its own.

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="assets/features/artwork.gif" width="100%" alt="Artwork Browser: two heroes tried on a game's page, the second one applied"><br>
      <h3>Artwork Browser</h3>
      <sub>Covers, heroes, logos and icons from <a href="https://www.steamgriddb.com/">SteamGridDB</a>, tried on the game's own page before you apply one. Icons and animated artwork are saved on your PC, so they show offline too.</sub>
    </td>
    <td width="50%" valign="top">
      <img src="assets/features/blur.gif" width="100%" alt="Theme settings: Window backdrop set to Desktop turns the window to glass, first Acrylic, then Mica"><br>
      <h3>Blurred windows</h3>
      <sub>Your desktop, blurred, behind the Steam windows you pick: the main window, Friends and chat, settings and dialogs, menus, toasts. Acrylic shows what's behind the window; Mica tints it with your wallpaper.</sub>
    </td>
  </tr>
  <tr>
    <td valign="top">
      <img src="assets/features/overlay.gif" width="100%" alt="The overlay over a game: a guide turned to its second section, then the game's discussions"><br>
      <h3>Guides and Discussions</h3>
      <sub>A game's Steam guides, forums, topics and replies, read and searched in the theme's overlay without leaving the game.</sub>
    </td>
    <td valign="top">
      <img src="assets/features/achievements.gif" width="100%" alt="An Achievements page: one list splits into the base game and two DLCs, each with its count and bar"><br>
      <h3>Achievement groups</h3>
      <sub>A game's achievements sorted by base game and DLC, each group with its count and progress. The groups come from <a href="https://steamhunters.com/">Steam Hunters</a>.</sub>
    </td>
  </tr>
</table>

The theme works without the companion. This is where each feature is, and what you get without it:

| Feature | Where to find it | Without the companion |
| --- | --- | --- |
| **Artwork Browser** | The picture button beside a game's controls | Not available |
| **Blurred windows** | **Theme settings → Appearance → Window backdrop → Desktop**, then **Blurred windows** and **Material** | Windows stay solid |
| **Guides and Discussions** | Their buttons in the overlay's bar | They open in Steam's own windows |
| **Achievement groups** | **Theme settings → Library → Group achievements → Game and DLC** | Groups follow Steam's own sets |
| **Checkout in your theme** | Steam's checkout page follows **Theme settings**: colours, font, corners and page width. An open page changes when you reload it. | Checkout keeps the theme's default look |

**Checkout in your theme** needs companion 1.3.0 or later and a Steam Enhanced version newer than 1.9.7. Blurring the chat over a web page needs companion 1.4.0 or later and a Steam Enhanced version newer than 1.9.12.

<br>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-install-light.svg">
  <img alt="Install" src="assets/readme/h-install.svg" width="100%">
</picture>

> [!IMPORTANT]
> **You need** the [Steam](https://store.steampowered.com/about/) desktop client on Windows 10 or 11, [Millennium](https://steambrew.app), and the [Steam Enhanced](https://github.com/NVHT/Steam-Enhanced) theme active with theme JavaScript on.
>
> Companion 1.2.0 and later need a Steam Enhanced version newer than 1.8.8. On 1.8.8 or older, use [companion 1.1.0](https://github.com/NVHT/Steam-Enhanced-Companion/releases/tag/v1.1.0).

1. Download `steam-enhanced-companion.star` from the [latest release](https://github.com/NVHT/Steam-Enhanced-Companion/releases/latest).
2. Put it in `Steam/millennium/plugins/`.
3. Turn on **Steam Enhanced Companion** in Millennium's plugin list and restart Steam.

Every version is in the [changelog](CHANGELOG.md).

<br>

<a name="artwork"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-artwork-light.svg">
  <img alt="Artwork Browser" src="assets/readme/h-artwork.svg" width="100%">
</picture>

> [!NOTE]
> Artwork Browser needs companion 1.2.1 or later and a Steam Enhanced version newer than 1.8.8.

1. Open a game in your Library and select **Artwork Browser** beside its controls.
2. The first time, get your [SteamGridDB API key](https://www.steamgriddb.com/profile/preferences/api), paste it under **Connect SteamGridDB** and select **Save**.
3. Pick **Portrait**, **Wide**, **Hero**, **Logo** or **Icon**, then a picture to try it on the page. You can filter by dimensions, style, language and file type.
4. **Apply** saves it. **Put back** returns the page to how it was.

**Use Steam display**, when it's there, stops the theme showing its own copy for that kind of artwork. The file stays on disk, and so does anything saved through Steam.

<details>
<summary><b>Where artwork is saved</b> &nbsp;<sub>files, formats and limits</sub></summary>
<br>

| Artwork | Saved as | Limit |
| --- | --- | --- |
| PNG or JPEG covers, heroes and logos | Steam's custom artwork. If Steam can't confirm the change, the companion writes the file itself. | 4 MiB |
| PNG icons | A copy for Steam Enhanced, such as `730_se_icon.png` | 4 MiB |
| Animated WebP | A copy for Steam Enhanced with every frame, such as `730_se_hero.webp` | 16 MiB |

The files the companion writes are in `Steam/userdata/<account ID>/config/grid/`. The `_se_` names keep the theme's copies apart from Steam's artwork.

</details>

<br>

<a name="privacy"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-privacy-light.svg">
  <img alt="Privacy" src="assets/readme/h-privacy.svg" width="100%">
</picture>

The companion never sends your Steam sign-in. Each feature contacts only the site it needs:

| Feature | Contacts | What it sends |
| --- | --- | --- |
| **Artwork Browser** | [SteamGridDB](https://www.steamgriddb.com/api/v2) | Your API key with the game's app ID, or a non-Steam game's name. Image downloads go without the key. |
| **Guides and Discussions** | Steam Community, signed out | The guide, game, forum or topic ID, the page number, your search words and your Steam language |
| **Achievement groups** | [Steam Hunters](https://steamhunters.com/) | The game's app ID |
| **Blurred windows** | Nothing | Nothing: it only talks to Windows |
| **Checkout in your theme** | Nothing | Nothing: it writes your theme settings to a stylesheet on this PC, and never reads the checkout page |

Your SteamGridDB key stays in Steam's local browser storage on this PC, separately for each Steam account. **API key → Remove** in the Artwork Browser forgets it.

<br>

<a name="questions"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-questions-light.svg">
  <img alt="Questions" src="assets/readme/h-questions.svg" width="100%">
</picture>

<details>
<summary><b>The plugin is on, but nothing changed</b></summary>
<br>

The companion answers only while Steam Enhanced is the active theme and its JavaScript is on. Check both in Millennium's settings, then press <kbd>Ctrl</kbd>+<kbd>R</kbd> to reload Steam's UI. Blurred windows and achievement groups also have to be turned on in [Theme settings](#features).

</details>

<details>
<summary><b>The blur went away</b></summary>
<br>

The blur goes whenever the plugin restarts: after an update, a build, or turning it off and on. So do your theme settings on Steam's checkout. Press <kbd>Ctrl</kbd>+<kbd>R</kbd> to reload Steam's UI and the theme asks for both again.

</details>

<details>
<summary><b>Acrylic and Mica look the same</b></summary>
<br>

Windows' own materials, and the rounded corners that come with them, need Windows 11 22H2 or later. On older versions every window gets the classic acrylic, whichever material is picked.

</details>

<details>
<summary><b>Why is my old artwork still loading from SteamGridDB?</b></summary>
<br>

Steam Enhanced saves previously linked icons and WebP files on your PC when it starts. If a download fails, it keeps the link and tries again on a later launch. You can also pick the image again and choose <b>Apply</b> while online.

</details>

<details>
<summary><b>What happens if I remove it?</b></summary>
<br>

Windows lose their blur, checkout goes back to the default look and the theme goes back to what it does without the companion. Artwork you've saved stays on disk.

</details>

<br>

<a name="build"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/h-build-light.svg">
  <img alt="Build" src="assets/readme/h-build.svg" width="100%">
</picture>

[Starlight](https://www.npmjs.com/package/@steambrew/starlight), Millennium's compiler, packs the plugin into one `.star` file. With Node.js and [LuaJIT](https://luajit.org), which runs the tests first:

```sh
npm install
npm run build
```

The build installs the `.star` into the Millennium it finds and restarts the running plugin. `npm run dev` does the same on every change.

<details>
<summary><b>Source and tests</b> &nbsp;<sub>what each file does</sub></summary>
<br>

The backend is Lua. Each feature's file defines the global functions the theme calls, marked `---@ffi`. Settings are in `millennium.toml`; `npm install` also writes the Lua editor types that `.luarc.json` reads.

| File | Does |
| --- | --- |
| `backend/main.lua` | Loads the plugin and clears blur and the checkout settings when it unloads |
| `backend/theme.lua` | Registers the active Steam Enhanced window and checks Millennium's theme and script settings |
| `backend/artwork.lua` | Searches SteamGridDB, lists and downloads artwork, and saves files in the account's grid folder |
| `backend/window_blur.lua` | `SetBlur`, `SetBlurUntitled` (menus), `SetBlurSized` (the chat over a web page), `HasBackdrops`, `Version` |
| `backend/guides.lua` | `GetGuide` |
| `backend/discussions.lua` | `GetDiscussions` |
| `backend/steamhunters.lua` | `GetAchievementGroups` |
| `backend/checkout.lua` | `SetCheckout`: the theme's settings on Steam's checkout |
| `backend/community.lua` | The Community page fetch Guides and Discussions share |
| `backend/web.lua` | The web request and address encoding the files above share |

`npm test` runs every test with [LuaJIT](https://luajit.org), without Steam or network access:

| Command | Checks |
| --- | --- |
| `luajit test/discussions.lua` | Discussion URLs |
| `luajit test/theme.lua` | Theme activation, web answers, artwork requests, downloads, local saves, recovery after a failed write and the checkout settings |
| `luajit test/window_blur.lua` | A blurred window gets its own settings back, and a window closing meanwhile doesn't stop the blur |

</details>

<br>

---

<p align="center">
  Made by <b>NVHT</b> · <a href="LICENSE">MIT License</a><br>
  <sub>Steam and the Steam logo are trademarks of Valve Corporation; Steam Enhanced Companion is an independent project, not affiliated with or endorsed by Valve.</sub>
</p>
