<p align="center">
  <img src="https://raw.githubusercontent.com/NVHT/Steam-Enhanced/assets/logo.png" alt="" width="56"><br>
  <b>Steam Enhanced Companion</b> · Changelog
</p>

<p align="center">
  <sub>What each version added. Each one is a <a href="https://github.com/NVHT/Steam-Enhanced-Companion/releases">release</a> with its <code>.star</code>: see the <a href="README.md#install">README</a>.</sub>
</p>

| Version | Date | In short |
| --- | --- | --- |
| [**1.4.0**](#v1-4-0) | Dec 25, 2026 | The chat over a web page blurs too, with a theme newer than 1.9.12 |
| [**1.3.0**](#v1-3-0) | Dec 22, 2026 | Checkout in your theme, with a theme newer than 1.9.7 |
| [**1.2.1**](#v1-2-1) | Dec 18, 2026 | Artwork saves whole again |
| [**1.2.0**](#v1-2-0) | Dec 18, 2026 | Artwork Browser; needs a theme newer than 1.8.8 |
| [**1.1.0**](#v1-1-0) | Dec 15, 2026 | Achievements grouped by base game and DLC |
| [**1.0.1**](#v1-0-1) | Dec 14, 2026 | Mica shows again |
| [**1.0.0**](#v1-0-0) | Dec 14, 2026 | The first release: blurred windows, and Guides and Discussions in the overlay |

<br>

<a name="v1-4-0"></a>

## 1.4.0 · Dec 25, 2026

> The chat you open over a web page can be blurred too, with a version of Steam Enhanced newer than 1.9.12.

**Blurred windows**
- **Chat over a web page**: the chat window the theme opens over the Store, Community and other web pages takes your **Window backdrop**, as Friends and chat do. It needs a Steam Enhanced version newer than 1.9.12; with 1.9.12, that chat stays solid and everything else here works.

<br>

<a name="v1-3-0"></a>

<details>
<summary><b>1.3.0</b> · Dec 22, 2026 · Steam's checkout can follow your theme settings, with a version of Steam Enhanced newer than 1.9.7.</summary>
<br>

**Web pages**
- **Checkout in your theme**: Steam's checkout page takes your colours, font, corners and page width from **Theme settings**. It needs a Steam Enhanced version newer than 1.9.7; with 1.9.7, checkout keeps the default look and everything else here works. An open checkout page changes when you reload it.

**Fixes**
- **Blurred windows**: a window that closed at the wrong moment could leave others with a blur you had turned off, or without one.
- **Artwork Browser**: if Steam closes while artwork is being replaced, the old picture is no longer lost.
- A slow SteamGridDB list holds up the companion's other features for 8 seconds at most, down from 12.

</details>

<br>

<a name="v1-2-1"></a>

<details>
<summary><b>1.2.1</b> · Dec 18, 2026 · Artwork from the Artwork Browser saves whole again.</summary>
<br>

**Fixes**
- **Artwork Browser**: **Apply** could save a broken 8-byte file in place of the picture ([#95](https://github.com/NVHT/Steam-Enhanced/issues/95)). Pictures, icons and animated artwork now save whole, and a download that comes in short is refused. Apply again any artwork that 1.2.0 saved broken.
- **Blurred windows**: the blur is also cleared when you switch to another theme and reload later.

**Changes**
- Animated artwork can be up to 16 MiB, down from 32: larger files ran out of time on slower connections.
- Downloads left behind when Steam closes partway are removed the next time the companion starts.

</details>

<br>

<a name="v1-2-0"></a>

<details>
<summary><b>1.2.0</b> · Dec 18, 2026 · Try SteamGridDB artwork on a game's page and save it, with a version of Steam Enhanced newer than 1.8.8.</summary>
<br>

**Needs a newer theme**
- This version needs a Steam Enhanced version newer than 1.8.8. With 1.8.8 or older, none of the companion's features work: stay on [1.1.0](https://github.com/NVHT/Steam-Enhanced-Companion/releases/tag/v1.1.0) until the theme updates.

**Library**
- **Artwork Browser**: covers, heroes, logos and icons from [SteamGridDB](https://www.steamgriddb.com/), tried on the game's page before you apply one. It needs your own SteamGridDB API key.
- **Offline artwork**: icons and animated WebP artwork are saved on your PC, so the theme shows them without a connection.

**Under the hood**
- The companion answers only while Steam Enhanced is the active theme and its JavaScript is on.

</details>

<br>

<a name="v1-1-0"></a>

<details>
<summary><b>1.1.0</b> · Dec 15, 2026 · A game's Achievements page groups its achievements by the base game and each DLC, from Steam Hunters.</summary>
<br>

**Library**
- **Achievement groups**: with the theme's **Group achievements** set to **Game and DLC**, the companion gets a game's groups from [Steam Hunters](https://steamhunters.com/), which sorts them by base game, DLC and update. Only the game's id is sent. Without the companion the theme groups by Steam's own sets.

</details>

<br>

<a name="v1-0-1"></a>

<details>
<summary><b>1.0.1</b> · Dec 14, 2026 · Mica shows again behind the windows you pick.</summary>
<br>

**Fixes**
- **Mica**: works again behind the windows set to it.

</details>

<br>

<a name="v1-0-0"></a>

<details>
<summary><b>1.0.0</b> · Dec 14, 2026 · The first release. Steam's windows show the desktop blurred behind them, and the overlay reads a game's Steam guides and discussions without leaving the game.</summary>
<br>

**Windows**
- **Blurred windows**: the desktop, blurred, behind the Steam windows the theme picks: the main window, Friends and chat, settings and dialogs, menus, toasts. Each window goes back as it was when the plugin unloads.
- **Material**: Acrylic or Mica. On Windows 11 22H2 and later both are Windows' own materials, with rounded corners; older versions get the classic acrylic.

**Overlay**
- **Guides**: a game's Steam guides, read in the theme's Guides card without their comments, mature games' too.
- **Discussions**: a game's forums, topics, replies and search, in the theme's Discussions card.
- Both read the Community signed out: only ids, the page, your search words and your language are sent.

</details>
