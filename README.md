<img src="media/icon.png" alt="FahllenUtils icon" width="128" align="right">

# FahllenUtils

A small collection of World of Warcraft utilities. Made for WoW Forever only.

- [Profession cooldowns](#profession-cooldowns): see when Mooncloth, transmutes
  and other long cooldowns are ready on all your characters.
- [Mail icon mover](#mail-icon-mover): move the minimap "you have new mail" icon
  anywhere on screen.
- [Raid panel mover](#raid-panel-mover): move the party and raid panel with the markers,
  ready check and leave party buttons.
- [Hide Status Bar 1](#hide-status-bar-1): get rid of the experience, reputation or
  honor bar, including in battlegrounds.
- [Auto-hide the menu and bag bars](#auto-hide-the-menu-and-bag-bars): show them only
  while you hover over them.
- [Debuff timers](#debuff-timers): keep timers below the icons when debuff rows grow
  upwards.

## Install

Copy the `FahllenUtils` folder into `Interface/AddOns` and restart the game. If
you use GitHub's **Download ZIP**, rename the extracted folder from
`FahllenUtils-main` to `FahllenUtils` first.

## Profession cooldowns

Click the pocket watch on the minimap to open the window. The **Cooldowns** tab lists
every tracked cooldown on your characters with the time left, ready ones first. Hover a row for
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
- Turn off **Allow moving the mail icon** in the options to lock it where it is.

This used to be a separate addon,
[Mail Icon Mover](https://github.com/mess110/MailIconMover). To keep your icon
position, log in once with both addons installed, then remove `MailIconMover`.

## Raid panel mover

The game keeps the party and raid panel at the left edge of the screen, and Edit Mode
can't move it. **Shift + left-drag** the open panel or its arrow to put it anywhere.
**Shift + right-click** puts it back. When collapsed, only the arrow shows where you
left it.

Party and raid frames that are still in their default place are attached to this panel,
so they move with it, and the panel can't be moved in combat. Place them yourself in
Edit Mode to separate them.

## Hide Status Bar 1

The game shows this bar in battlegrounds even if you don't want it. Tick **Hide
Status Bar 1** in the options to hide it everywhere, and untick it to bring it back. It is off by default, and Status Bar 2 is not affected.

## Auto-hide the menu and bag bars

Tick **Auto-hide the menu bar** or **Auto-hide the bag bar** in the options to fade that
bar out until you move the mouse over it. Both are off by default. The bars stay visible
in Edit Mode, and the menu also stays visible on the vehicle bar.

## Debuff timers

To make debuff rows start at the bottom and grow upwards, open Edit Mode, select the
debuff frame and set **Icon Wrap** to **Up**. The game then also moves the timers above
the icons. FahllenUtils keeps them below. This is on by default; turn off **Keep debuff
timers below the icons** in the options to get the game's own placement.

## Options

The **Options** tab of the window has a checkbox for each of these:

- Show the minimap button
- Allow moving the mail icon
- Allow moving the party and raid panel
- Hide Status Bar 1
- Auto-hide the menu bar
- Auto-hide the bag bar
- Keep debuff timers below the icons

They are saved per WoW account.

## Commands

| Command | What it does |
| --- | --- |
| `/futils` | Open or close the window |
| `/futils minimap` | Show or hide the minimap button |
| `/futils forget First Last` | Remove a character from the list |
| `/futils help` | List the commands |
| `/mim reset` | Put the mail icon back on the minimap |

## License

MIT, see [LICENSE](LICENSE). The libraries in `Libs` (LibStub, CallbackHandler,
LibDataBroker and LibDBIcon) belong to their own authors.
