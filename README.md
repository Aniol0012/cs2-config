# CS2 Config

<div align="center">

[![Counter-Strike 2](https://img.shields.io/badge/Counter--Strike_2-1B2838?style=flat-square&logo=steam&logoColor=white)](https://store.steampowered.com/app/730/CounterStrike_2/)
[![Download ZIP](https://img.shields.io/badge/Download-ZIP-F5A623?style=flat-square&logo=github&logoColor=white)](https://github.com/Aniol0012/cs2-config/archive/refs/heads/main.zip)

My personal Counter-Strike 2 config for matches, practice and demo review.

</div>

## Installation

1. [Download the ZIP](https://github.com/Aniol0012/cs2-config/archive/refs/heads/main.zip) and extract it.
2. In your Steam Library, right-click **Counter-Strike 2** and select **Manage → Browse local files**.
3. From the folder Steam opens, go to `game\csgo\cfg` and copy the extracted `.cfg` files directly into it.

## Launch options

In Steam, right-click **Counter-Strike 2** and go to **Properties → General → Launch Options**. Add the following line to load the config every time you start CS2.

```text
-console +exec autoexecs2.cfg
```

`-console` opens the developer console on startup. Look for `AUTOEXEC LOADED` to confirm the config ran.

## Files

- `autoexecs2.cfg` - Main config file with all settings and binds. This file is executed automatically on game launch.
- `practice.cfg` - Config for practice and demo review. This file is executed when you run `exec practice.cfg` in the console.
- `listenserver.cfg` - Config for listen server. This file is executed when you host a server for yourself or friends, such as with `map de_dust2` or `map workshop/1234567890`.    