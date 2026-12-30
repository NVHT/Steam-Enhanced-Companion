<picture><source media="(prefers-color-scheme: light)" srcset="assets/readme/releases/1.7-light.png"><img alt="Steam Enhanced Companion 1.7" src="assets/readme/releases/1.7.png" width="100%"></picture>

<a name="v1-7-1"></a>

## 1.7.1 · Dec 30, 2026

> Large artwork in fewer, bigger downloads.

**Artwork Browser**
- **Large pictures** come in parts of up to 5 MiB, once 1 MiB, so an animated one needs far fewer requests. Each part stays within what Millennium can hand to the theme.

Works best with **Steam Enhanced 1.11.0 or later**, which shows an animated picture’s first frame while the rest loads.

## Earlier Releases

<details>
<summary><b>1.7 · Updates in Place</b> · Dec 29, 2026 · 1 version</summary>
<br>

> The companion updates from Millennium’s settings

<a name="v1-7-0"></a>

<details>
<summary><b>1.7.0</b> · Dec 29, 2026 · The companion updates from Millennium’s settings.</summary>
<br>

**Updates**
- **Check for Updates**: **Updates** in Millennium’s settings lists the companion too. It looks for a new version once a day, and downloads one only when you select **Download**.
- **Checked first**: a new version is installed only if its size, SHA-256 and publisher’s signature match. The one it replaces stays beside it as a backup.
- **Your choice**: turn off Millennium’s check for plugin and theme updates and the daily check stops too.

**Needs Steam Enhanced 1.10.10 or later** to update from Millennium’s settings. With an older version everything else works as before. Install this version by hand: updates start with the one after it.

</details>

</details>

<details>
<summary><b>1.6 · Themed Startup</b> · Dec 26 – 29, 2026 · 6 versions</summary>
<br>

> Steam starts in the theme’s look, with blurred windows on Linux and see-through ones on any desktop

<a name="v1-6-5"></a>

<details>
<summary><b>1.6.5</b> · Dec 29, 2026 · No more flash behind a menu, and a repaired Reload UI.</summary>
<br>

**Blurred Windows**
- **A blurred window** keeps its blur as a menu opens from it, on Windows 11. It flashed grey for a moment.

**Themed Startup**
- **Reload UI**: the change that keeps the Friends window from opening by itself could break one of Steam’s own files. It no longer does.

**Needs Steam Enhanced 1.10.9 or later** for menus without the flash. With an older version everything else works as before.

</details>

<a name="v1-6-4"></a>

<details>
<summary><b>1.6.4</b> · Dec 29, 2026 · See-through windows with no blur, on any desktop, and a dark Friends window from its first frame.</summary>
<br>

**Blurred Windows**
- **Translucent**: a new material that shows what’s behind Steam’s windows as it is, with no blur. It works on Windows and on any Linux desktop, GNOME too, where an extension of your own may add the blur.

**Themed Startup**
- **The Friends window** is dark from its first frame, as the main and sign-in windows are.
- **Reload UI** no longer opens the Friends window by itself. One left open when Steam closed still comes back at the next start.
- **Another theme** no longer needs a Steam restart to get its own first frame back: the second start or Reload UI after the switch has it.

**Needs Steam Enhanced 1.10.8 or later** for Translucent. With an older version everything else works as before.

</details>

<a name="v1-6-3"></a>

<details>
<summary><b>1.6.3</b> · Dec 27, 2026 · Guides and discussions moved into the theme.</summary>
<br>

**Guides and Discussions**
- **Read by the theme itself** since Steam Enhanced 1.10.5, so the companion no longer fetches them.

**Needs Steam Enhanced 1.10.5 or later** for guides and discussions in the overlay’s cards. With an older version they open in Steam’s own windows and everything else works as before.

</details>

<a name="v1-6-2"></a>

<details>
<summary><b>1.6.2</b> · Dec 27, 2026 · SteamGridDB artwork of any size, on a slow connection too.</summary>
<br>

**Artwork Browser**
- **Any size**: a picture from SteamGridDB downloads in short parts, so there is no size limit, and a slow connection no longer runs out of time. A part that fails is asked for again.

**Checkout in Your Theme**
- **Your settings** are kept in the theme’s own folder, in place of a stray file beside it.

**Needs Steam Enhanced 1.10.4 or later** for both. With an older version everything works as before.

</details>

<a name="v1-6-1"></a>

<details>
<summary><b>1.6.1</b> · Dec 27, 2026 · The Artwork Browser saves large pictures too.</summary>
<br>

**Fixes**
- **Artwork Browser**: **Apply** failed on PNG and JPEG pictures over 4 MiB, as many 3840 × 1240 heroes are. Covers, heroes and logos from SteamGridDB can now be up to 16 MiB, as animated ones could.

</details>

<a name="v1-6-0"></a>

<details>
<summary><b>1.6.0</b> · Dec 26, 2026 · Steam starts in the theme’s look, and Linux gets blurred windows on KDE Plasma and Hyprland.</summary>
<br>

**Blurred Windows**
- **Linux**: your desktop shows, blurred, behind Steam’s windows on KDE Plasma and Hyprland. It needs their blur effect and Steam’s GPU rendering on. Toasts stay solid, and so do other desktops.
- **The main window** on Linux takes a change of this setting at the next Steam start.
- **Needs Steam Enhanced 1.10.2 or later**. With an older version Linux windows stay solid and everything else here works.

**Themed Startup**
- **Steam’s splash** has the theme’s look, from the next Steam start. Turn the companion off, or pick another theme, and Steam’s own comes back.
- **The sign-in and main windows** are dark from their first frame, in place of a flash of Steam’s own colours.

**Fixes**
- **Linux**: Millennium’s settings are found where they are kept there, outside Steam’s folder.

</details>

</details>

<details>
<summary><b>1.5 · More Kinds of Artwork</b> · Dec 25, 2026 · 1 version</summary>
<br>

> Square covers, icon files and more of your own pictures in the Artwork Browser

<a name="v1-5-0"></a>

<details>
<summary><b>1.5.0</b> · Dec 25, 2026 · Square covers, icon files and more of your own pictures in the Artwork Browser.</summary>
<br>

**Artwork Browser**
- **Square covers**: pick them under **Dimensions** in **Filters**.
- **Icon files**: icons that SteamGridDB has only as `.ico` are listed too, and saved as PNG.
- **Your own pictures**: icons and WebP covers, heroes and logos save as well, up to 8 MiB each.
- **Tags**: show only the artwork with the tags you pick, such as Humor.
- **Needs Steam Enhanced 1.10.0 or later**. With an older version the Artwork Browser works as before.

</details>

</details>

<details>
<summary><b>1.4 · Blurred Chats</b> · Dec 25, 2026 · 1 version</summary>
<br>

> The chat you open over a web page can be blurred too

<a name="v1-4-0"></a>

<details>
<summary><b>1.4.0</b> · Dec 25, 2026 · The chat you open over a web page can be blurred too.</summary>
<br>

**Blurred Windows**
- **Chat over a web page**: the chat window the theme opens over the Store, Community and other web pages takes your **Window Backdrop**, as Friends and Chat do.
- **Needs Steam Enhanced 1.9.13 or later**. With an older version that chat stays solid and everything else here works.

</details>

</details>

<details>
<summary><b>1.3 · Themed Checkout</b> · Dec 22, 2026 · 1 version</summary>
<br>

> Steam’s checkout can follow your theme settings

<a name="v1-3-0"></a>

<details>
<summary><b>1.3.0</b> · Dec 22, 2026 · Steam’s checkout can follow your theme settings.</summary>
<br>

**Checkout**
- **Checkout in Your Theme**: Steam’s checkout page takes your colours, font, corners and page width from **Theme Settings**. An open checkout page changes when you reload it.
- **Needs Steam Enhanced 1.9.8 or later**. With an older version checkout keeps the default look and everything else here works.

**Fixes**
- **Blurred Windows**: a window that closed at the wrong moment could leave others with a blur you had turned off, or without one.
- **Artwork Browser**: if Steam closes while artwork is being replaced, the old picture is no longer lost.
- **Slow lists**: a slow SteamGridDB list holds up the companion’s other features for 8 seconds at most, down from 12.

</details>

</details>

<details>
<summary><b>1.2 · The Artwork Browser</b> · Dec 18, 2026 · 2 versions</summary>
<br>

> Try SteamGridDB artwork on a game’s page and save it

<a name="v1-2-1"></a>

<details>
<summary><b>1.2.1</b> · Dec 18, 2026 · Artwork from the Artwork Browser saves whole again.</summary>
<br>

**Fixes**
- **Artwork Browser**: **Apply** could save a broken 8-byte file in place of the picture ([#95](https://github.com/NVHT/Steam-Enhanced/issues/95)). Pictures, icons and animated artwork now save whole, and a download that comes in short is refused. Apply again any artwork that 1.2.0 saved broken.
- **Blurred Windows**: the blur is also cleared when you switch to another theme and reload later.

**Changes**
- **Animated artwork** can be up to 16 MiB, down from 32. Larger files ran out of time on slower connections.
- **Leftover downloads** from Steam closing partway are removed the next time the companion starts.

</details>

<a name="v1-2-0"></a>

<details>
<summary><b>1.2.0</b> · Dec 18, 2026 · Try SteamGridDB artwork on a game’s page and save it.</summary>
<br>

**Artwork**
- **Artwork Browser**: covers, heroes, logos and icons from [SteamGridDB](https://www.steamgriddb.com/), tried on the game’s page before you apply one. It needs your own SteamGridDB API key.
- **Offline artwork**: icons and animated WebP artwork are saved on your PC, so the theme shows them without a connection.

**Under the hood**
- **Needs Steam Enhanced 1.9.0 or later**. With 1.8.8 or older none of the companion’s features work: stay on [1.1.0](https://github.com/NVHT/Steam-Enhanced-Companion/releases/tag/v1.1.0) until the theme updates.
- **Active theme only**: the companion answers only while Steam Enhanced is the active theme and its JavaScript is on.

</details>

</details>

<details>
<summary><b>1.1 · Achievement Groups</b> · Dec 15, 2026 · 1 version</summary>
<br>

> Achievements grouped by the base game and each DLC

<a name="v1-1-0"></a>

<details>
<summary><b>1.1.0</b> · Dec 15, 2026 · Achievements grouped by the base game and each DLC.</summary>
<br>

**Achievements**
- **Achievement Groups**: with the theme’s **Group Achievements** set to **Game and DLC**, the companion gets a game’s groups from [Steam Hunters](https://steamhunters.com/), which sorts them by base game, DLC and update. Only the game’s ID is sent. Without the companion the theme groups by Steam’s own sets.

</details>

</details>

<details>
<summary><b>1.0 · The First Release</b> · Dec 14, 2026 · 2 versions</summary>
<br>

> Blurred windows, and guides and discussions over your game

<a name="v1-0-1"></a>

<details>
<summary><b>1.0.1</b> · Dec 14, 2026 · Mica shows again behind the windows you pick.</summary>
<br>

**Fixes**
- **Mica** works again behind the windows set to it.

</details>

<a name="v1-0-0"></a>

<details>
<summary><b>1.0.0</b> · Dec 14, 2026 · The first release: blurred windows, and guides and discussions over your game.</summary>
<br>

**Windows**
- **Blurred Windows**: the desktop, blurred, behind the Steam windows the theme picks: the main window, Friends and Chat, settings and dialogs, menus and toasts. Each window goes back as it was when the plugin unloads.
- **Material**: Acrylic or Mica. On Windows 11 22H2 and later both are Windows’ own materials, with rounded corners. Older versions get the classic acrylic.

**Overlay**
- **Guides**: a game’s Steam guides, read in the theme’s Guides card without their comments, mature games’ too.
- **Discussions**: a game’s forums, topics, replies and search, in the theme’s Discussions card.
- **Signed out**: both read the Community without your account. Only IDs, the page, your search words and your language are sent.

</details>

</details>
