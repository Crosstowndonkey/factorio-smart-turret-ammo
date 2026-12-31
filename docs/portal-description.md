Gun, rocket, railgun and artillery turrets - and artillery wagons - keep themselves stocked with the **best ammo in reach**. No interfaces, no extra buildings, no inserter spaghetti.

- **On planets**, construction robots bring ammo from your logistic network.
- **On space platforms**, the hub throws it across from its inventory.
- **Upgrades itself:** when your network has a full load of better ammo, the old ammo goes back to storage and the better ammo goes in (on planets, once the turret stops shooting). Yellow < red < uranium, rocket < explosive rocket - and quality multiplies damage, so legendary yellow beats normal red.
- **Never left low:** an empty turret takes the best ammo there is a refill's worth of, and a low turret whose ammo has run out swaps to another ammo with a full load to spare.
- **Shares scarce ammo:** no turret asks for ammo another turret is already waiting for, and a request that can't be finished is given up, so none sits empty while other ammo is in storage.
- **Pick the ammo yourself:** open a turret and use the **Auto-load ammo** panel beside its window. The picker only shows ammo that turret can fire (with quality). **Auto (best)** goes back to automatic. Copy / paste settings copies the choice, and blueprints, quality upgrades and rebuilt turrets remember it.
- **Switch one turret off:** the **Off** button leaves that turret alone.
- **See what it is waiting for:** the panel says if ammo is on its way, no robots reach the turret, an inserter feeds it, or there is none in storage.

## Works with other mods
- Any modded ammo turret or artillery is handled automatically.
- Works in the base game alone too - no Space Age or Quality mod needed - and with Space Exploration or Krastorio 2.
- Every ammo item from every mod is scored by its damage while the game loads (following projectiles, artillery shells, clusters and nested effects; area damage counts for more).
- **Never uses dangerous ammo:** anything that makes a nuclear explosion, spawns units (like the capture robot rocket) or has a blast wider than 10 tiles - from any mod, even when the blast hides inside the explosion it makes (Cerys' neutron bomb). Space Exploration's plague bomb is never used either. Ammo you load by hand is left alone.

## Settings (Settings > Mod settings > Map)
| Setting | Default |
|---|---|
| Ammo to keep in each turret (capped at one stack) | 20 |
| Refill when below (% of the amount kept) | 40 |
| Ammo to leave in storage (of each kind and quality) | 0 |
| Swap worse ammo for better ammo | on |
| Pause requests while a turret is shooting | off |
| Skip turrets fed by inserters | on |
| Use ammo carried by players and spidertrons | off |
| Turrets checked per tick | 20 |
| Use ammo from other mods | on |
| Never use these ammo items (comma-separated names) | empty |

## Good to know
- Turrets are checked in rotation, at most once a second each, so big bases stay cheap.
- Artillery wagons are only loaded while their train is standing still.
- The ammo in your inventory (or a spidertron's trunk) is never handed out, unless you turn that setting on.
- Before you have construction robots the mod does nothing at all; hand-fed turrets are left as they are.
- A turret low on an ammo that has run out switches to another ammo only when a full load of it is there, so it never swaps back and forth.
- A picked ammo that you later block (the "Never use" setting) is set aside: the turret keeps the ammo it has, then gets the best allowed ammo, until the pick is allowed again.

## For mod authors
```lua
remote.call("smart-turret-ammo", "set_ammo_score", "my-ammo", 30)    -- use it, as if it did 30 damage
remote.call("smart-turret-ammo", "set_ammo_score", "my-ammo", false) -- never use it
remote.call("smart-turret-ammo", "set_turret_ammo", turret, "piercing-rounds-magazine", "normal") -- lock one turret
```

Source code and tests: [GitHub](https://github.com/Crosstowndonkey/factorio-smart-turret-ammo) (MIT).

Questions, bug reports or ideas: come and chat on the [Donkeywork Games Discord](https://discord.gg/AabyFdsP5p) (#mod-bugs for bugs).
