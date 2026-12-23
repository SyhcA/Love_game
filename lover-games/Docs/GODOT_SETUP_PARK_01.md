# Godot setup — park location 01
1. Open `lover-games/project.godot` in Godot 4.8.
2. Let Godot import all PNG resources.
3. Run the project. The working branch uses `Maps/Locations/park_location_01.tscn` as its main scene.
4. Press E near the rabbit, NPC or either ice-cream cup.
5. Press E to advance dialogue lines; for an item card, press E to close it.
6. Replace the rabbit placeholder art with an AnimatedSprite2D SpriteFrames resource containing `eat` and `hop` animations.
7. Add the NPC animation named `lover_right` later; until then the script falls back to `idle_right`.
8. Assign the two photos to the exported `item_photo` fields and replace the placeholder descriptions.
9. Set collision shapes and art to match the final map once the user's selected assets are available.

Interaction areas use the existing player group name `Players`; the NPC is intentionally not part of that group, so the follower script finds the actual player.
