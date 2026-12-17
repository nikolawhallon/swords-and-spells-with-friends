# Swords And Spells With Friends

An expansion of Swords With Friends.

# Some Technical Notes

The following is how I layer rending - this is important for shaders.

| Thing                | Z-Index |
| :---                 |    ---: |
| Walls                |      -2 |
| Ground               |      -2 |
| Torch BackBufferCopy |      -1 |
| Torch ColorRect      |      -1 |
| Everything Else      |       0 |
| Pipes                |       1 |
| Gosohs               |       2 |

The following is how I define my physics layers.

| Thing  | Collision Layer |
| :---   |            ---: |
| Walls  |               1 |
| Pipes  |               1 |
| Bodies |               2 |
| Areas  |               3 |

The intention is: units have bodies and areas - areas are always allowed
to collide with other areas. Bodies move with `move_and_slide`. Flyers'
bodies don't collide with anything.

Walls and pipes are on Physics Layer 0 = Collision Layer 1 and Mask 1.

Heroes' bodies are on Layer 2 and Mask 1.
Heroes' Hitboxes are on Layer 3 and Masks 3.

Swords are on Layer 3 and Mask 3.
Items are on Layer 3 and Mask 3.

Dwellers' bodies by default are on Layer 2 and Mask 1.
Dwellers' Hitboxes are on Layer 3 and Masks 3.

All Flyers, including Gosohs, set their bodies' Collision Layer and Mask off in code.
