# Swords And Spells With Friends

An expansion of Swords With Friends.

# Some Technical Notes

The following is how I layer rending - this is important for shaders.
Specifically, since Torches are drawn after Lanterns, the Torch shader
needs to know how to recolor things the Lantern shader may have colored.

| Thing                  | Z-Index |
| :---                   |    ---: |
| Tiles                  |      -3 |
| Lantern BackBufferCopy |      -2 |
| Lantern ColorRect      |      -2 |
| Torch BackBufferCopy   |      -1 |
| Torch ColorRect        |      -1 |
| Everything Else        |       0 |
| Pipes                  |       1 |
| Gosohs                 |       2 |

The following is how I define my physics layers.

| Thing  | Collision Layer |
| :---   |            ---: |
| Walls  |               1 |
| Pipes  |               1 |
| Bodies |               2 |
| Areas  |               3 |

The intention is: units have bodies and areas called hitboxes - hitboxes are always allowed
to collide with other areas. Bodies move with `move_and_slide`. Flyers'
bodies don't collide with anything.

Walls and pipes are on Physics Layer 0 = Collision Layer 1 and Mask 1. Mask 1 is technically
unneeded, but hey, these are the defaults

Heroes' bodies are on Layer 2 and Mask 1.
Heroes' Hitboxes are on Layer 3 and Masks 3.

Swords and WindCuts are on Layer 3 and Mask 3.
Items are on Layer 3 and Mask 3.

Dwellers' bodies by default are on Layer 2 and Mask 1.
Dwellers' Hitboxes are on Layer 3 and Masks 3.

All Flyers, including Gosohs, set their bodies' Collision Layer and Mask off in code.

# Notes About Spells

I will keep technical musings on spells here. I have documentation for spell
design elsewhere.

## Lantern

Right now Dwellers who touch a Lantern flee from it, as they do from Torches.
However, since Lanterns move with Heroes, this gives Heroes the ability to
effectively "push" Dwellers - even frozen or shaking or delirius Dwellers.
This could get solved if I make it such that Dwellers die when they touch
Lantern light - however, I feel like that suggests that Dwellers should flee
from Lantern light well before they are touched by it.

This spell has an issue since elsewhere in the code - if a Dweller is
in Lantern light when the Lantern spawns, the `area_entered` signal doesn't
fire, so they just get stuck with ill-defined behavior.

## Tremor

I feel like there should be a still confusion state between shaking and fleeing
for Dwellers, using the same dizzy animation as Delirium.

We also need to make the View shake of any peer who has the location Hero in their View.

## Heal and Poise

We need a "rejuvenation" effect - I think it should be done as a transient.

## Revive and Salvation

We need a "respawn" effect. This effect should also occur on level restarts.

## Vanish (not implemented yet)

Vanish makes enemies not target the Rogue, and also make the Rogue invincible, for a short
amount of time. This feels lazy and off. Maybe we keep the un-targetability and invincibility
but we cancel Vanish as soon as an item is held or the sword is used. This would help with
the stealth-nature of the spell, but Vanishing to search for the key, then using Steal to grab
it, and then having the Wizard Zoom the Rogue to the door could be too powerful. Maybe
we keep un-targetability, give Vanish a long time, still undo it with sword or items, but
remove invincibility? Then the challenge is in getting to the key via your dexterity.
That might be too stressful, given how chaotic the field can get - and the more I think
about it, the more I feel the Vanish-Steal-Zoom combo is perfectly reasonable.

## Blink, Zoom, and Heist

These will require a new function similar to `get_random_floor_position_outside_all_views`
but more like `get_random_floor_position_near_position`.

## Enrage, Fury, and the Haven spells

These require destroying tiles, so I need to figure out how to manage that first.

## Amplify and Euphoria

Require double stat implementation first.
