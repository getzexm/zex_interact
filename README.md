# zex_interact

What to press, at the bottom right of the screen: a white key, and what it does on its left. It goes above the speedometer. It needs no other resource, and works with any script.

A resource for [ZexM](https://getzexm.com) servers. Version `1.0.1`, the one that comes with ZexM 0.4.6. It is public and you can modify it: see [the license](#license). What changed: [CHANGELOG](CHANGELOG.md).

> [!WARNING]
> The ZEX resources are still in beta. Names and settings can change between two versions.

| | |
|---|---|
| Needs | a ZexM server |
| Works better with | [`zexframework`](https://github.com/getsixm/zex) |
| Documentation | [getzexm.com/docs/zex/prompt](https://getzexm.com/docs/zex/prompt/) |

## Install

A server created with the ZexM launcher already has this resource. To add it to another server, or to take this version:

1. Stop the server. If it already has a folder `zex_interact`, keep a copy: your changes would be lost.
2. Put this repository in the `resources` folder of the server. The folder must be named exactly `zex_interact`: in the ZIP of GitHub, it is `zex_interact-main`, rename it.
3. In `server.cfg`:

```cfg
ensure zex_interact
```

4. Start the server.

## In your script

```lua
-- Client. The key of the player is shown: 38 is E, 23 is F, the usual numbers.
exports.zex_interact:ShowPrompt(38, 'Open the garage')

-- Several choices, one line each
exports.zex_interact:ShowPrompt({ { key = 38, text = 'Open the garage' }, { key = 23, text = 'Lock it' } })

-- A key to hold for two seconds: a ring fills around it, then done() is called
exports.zex_interact:ShowPrompt({ key = 38, text = 'Search the trunk', hold = 2000, done = function() search() end })

exports.zex_interact:HidePrompt()
```

| Function (client) | What it does |
|---|---|
| `ShowPrompt(key, text)` | shows one prompt; returns `true`. `exports.zex_interact:ShowPrompt(38, 'Open the garage')` |
| `ShowPrompt(cards)` | one card `{ key, text, hold, done, vehicle }`, or a list of them; returns `true` |
| `HidePrompt()` | removes the prompt of your resource |
| `ShowPromptFor(owner, key, text)` | for a resource that shows prompts for others: `owner` is the name of the resource it belongs to |
| `HidePromptFor(owner)` | removes the prompt of that resource |

- Show again to change it. The same text again costs nothing.
- It only shows: your script reads the key, except with `hold`.
- Each resource has its own prompt, and it goes away when the resource stops.
- `key` can be a word: `'E'`, `'Space'`. With `hold`, it must be a control number.
- No key: only the text. A long text goes to the next line.
- The usual colours and new lines work: `~r~`, `~s~`, `~n~`.
- In a vehicle, nothing is shown, unless the card says `vehicle = true`: `{ key = 38, text = 'Refuel', vehicle = true }`. The help texts of scripts made for other platforms are always shown.
- While a script hides the whole display (`DisplayHud(false)`), like in a film, nothing is shown, unless the card says `film = true`. The photos of the characters use it, to say how to stop.

- Another speedometer, or anything else in that corner (in client): `TriggerEvent('zex_interact:lift', 12, 'my_speedo')` puts the prompts above it. The number is its height, in hundredths of the height of the screen; `0` when it is gone. `zex_speedo` does it.

## The scripts made for other platforms

They need nothing: their help texts (`DisplayHelpText…`) are shown the same way. `Press ~INPUT_CONTEXT~ to open` becomes a prompt with the key. With `Config.HelpTexts = false`, ZexM draws them itself.

## With zexframework

`ZEX.ShowPrompt` and `ZEX.HidePrompt` use this resource. Without it they return `false` and nothing breaks. The colour (`Config.Notify.Accent`) and the language of zexframework are used here.

## Settings

`config.lua`: `Accent` (the colour) and `Language`, only read without zexframework; `HelpTexts`, just above.

## Another resource instead

With zexframework, its name in `Config.Resources.Interact`: it needs the client exports `ShowPromptFor(owner, key, text)` (`true` when it is shown) and `HidePromptFor(owner)`. `ZEX.ShowPrompt` and the points of ZEX then use it. For the help texts of other scripts (`DisplayHelpText…`): "Use your own prompts" in the README of zexframework.

## Your own style

Change `page/index.html`. From another script, the colour and the language of the prompts:

```lua
TriggerEvent('zex_interact:style', { accent = '#3b82f6', lang = 'fr' })   -- client; send it again on 'zex_interact:ready'
```

## Report a problem

Open an issue with the version of ZexM, what you did and what the console says. Issues are public: never paste your `server.cfg`, a password, an IP address or the license of a player.

## License

Public and modifiable: you may use this resource and change it for your own servers. You may not redistribute or sell it, even modified. The files that your server sends to the players who join it do not count as redistribution. The whole text: [LICENSE](LICENSE). The fonts have their own license, next to them.

The framework, `zexframework` and `zex_sql`, is under another license, MIT: [github.com/getsixm/zex](https://github.com/getsixm/zex).

ZexM is not affiliated with Rockstar Games or Take-Two Interactive.
