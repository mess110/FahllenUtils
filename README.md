<img src="media/icon.png" alt="FahllenUtils icon" width="128" align="right">

# FahllenUtils

A small collection of World of Warcraft utilities. Made for WoW Forever only.

- [Profession cooldowns](#profession-cooldowns): see when Mooncloth, transmutes
  and other long cooldowns are ready on all your characters.
- [Mail icon mover](#mail-icon-mover): move the minimap "you have new mail" icon
  anywhere on screen.

## Install

Copy the `FahllenUtils` folder into `Interface/AddOns` and restart the game. If
you use GitHub's **Download ZIP**, rename the extracted folder from
`FahllenUtils-main` to `FahllenUtils` first.

## Profession cooldowns

Click the pocket watch on the minimap to open the window. It lists every tracked
cooldown on your characters with the time left, ready ones first. Hover a row for
the exact date and time, or hover the minimap button for a quick overview.

Log in once on each character that has a cooldown. The game only shows an addon
the character you are playing, so the others appear after their first login and
count down from there.

What it tracks:

- **Mooncloth**
- **Transmutes**, one row per alchemist (Arcanite if they know it)
- **Salt Shaker**
- Any other recipe with at least an hour left on its cooldown, picked up when you
  open that profession

Click a ready cooldown on the character you are playing to make it. If the
profession is closed, the first click opens it and the second one crafts. The Salt
Shaker is an item, so use it from your bags.

Cooldowns are saved per WoW account.

## Mail icon mover

When you have mail, hover the mail icon:

![The mail icon tooltip with the Shift-drag hint](media/mail-icon.png)

- **Shift + left-drag** moves it anywhere on screen. Without Shift it stays put,
  so you can't move it by accident.
- **Shift + right-click** puts it back where the game had it.

This used to be a separate addon,
[Mail Icon Mover](https://github.com/mess110/MailIconMover). To keep your icon
position, log in once with both addons installed, then remove `MailIconMover`.

## Commands

| Command | What it does |
| --- | --- |
| `/futils` | Open or close the cooldown window |
| `/futils minimap` | Show or hide the minimap button |
| `/futils forget First Last` | Remove a character from the list |
| `/futils help` | List the commands |
| `/mim reset` | Put the mail icon back on the minimap |

## License

MIT, see [LICENSE](LICENSE). The libraries in `Libs` (LibStub, CallbackHandler,
LibDataBroker and LibDBIcon) belong to their own authors.
