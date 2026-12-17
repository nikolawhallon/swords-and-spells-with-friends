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
| Bodies |               2 |
| Areas  |               3 |
| Pipes  |               4 |

The intention is: units have bodies and areas - areas are always allowed
to collide with other areas. Bodies move with `move_and_slide`. Flyers'
bodies don't collide with anything. Glom bodies don't collide with pipes,
but collide with everything else. Eventually I should could change this
to have pipes spawn Gloms just outside their faces - of even cooler,
Gloms could enter a pipe, dissappear, and then re-emerge from any
other pipe in the level.

Eventually, I need the concept of units or items inside pipes anyways,
for the Tubelube and Fourway enemy. We could have units inside pipes
snap to the pipe and display as pipe buldges. Gloms can freely traverse
pipes, items move with the pipe and cannot be picked up, and other units
stay still/stick in the pipe (for Tubelubes and Fourways, they eventually
are spit or shit out, green pipes don't swallow so items or non-Glom units
can't enter them anyways).

Walls are on Physics Layer 0 = Collision Layer 1 and Mask 1.
Pipes are on Physics Layer 1 = Collision Layer 4 and Mask 1.

TODO: it is unclear if walls or pipes even need a Collision Mask.

Heroes' bodies are on Layer 2 and Mask 1 and 4.
Heroes' Hitboxes are on Layer 3 and Masks 3.

Swords are on Layer 3 and Mask 3.
Items are on Layer 3 and Mask 3.

Dwellers' bodies by default are on Layer 2 and Mask 1 and 4.
Dwellers' Hitboxes are on Layer 3 and Masks 3.

All Flyers, including Gosohs, set their bodies' Collision Layer and Mask off in code.
Gloms set their bodies' Collision Mask 4 off in code.
