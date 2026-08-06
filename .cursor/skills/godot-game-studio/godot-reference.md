# Godot / GDScript reference (condensed)

Source: Claude Code Game Studios `godot-specialist` + `godot-gdscript-specialist` (adapted).

## Scene / nodes

- Composition over deep inheritance; shallow scene trees
- Self-contained scenes; no implicit parent path hacks
- `@onready` + `%UniqueName` preferred
- Instantiate with `PackedScene`, not manual duplicate trees

## Typing & naming

```gdscript
var health: float = 100.0
func take_damage(amount: float) -> void:
@onready var bar: ProgressBar = %HealthBar
signal health_changed(new_health: float)
```

- Classes `PascalCase`, funcs/vars `snake_case`, constants `SCREAMING_SNAKE`
- Private: `_prefix`; signal callbacks `_on_*`

## File section order

1. `class_name` / `extends`
2. const / enum
3. signals
4. `@export`
5. public / private vars
6. `@onready`
7. `_ready` / `_process` / `_physics_process`
8. public methods → private → `_on_*`

## Signals

- Child → parent / broadcast: signals
- Parent → child: methods
- Typed signal args; connect in `_ready`
- `CONNECT_ONE_SHOT` for one-shots; disconnect on free
- No signal connect inside `_process`

## Async

- `await` timers / animation / signals
- After `await`, check `is_instance_valid(self)` when needed
- Avoid long await chains — split functions

## Performance

- `set_process(false)` / `set_physics_process(false)` when idle
- Tween instead of manual lerp in `_process` when possible
- Cache `@onready`; use `&"name"` StringName in hot compares
- Typed arrays; Dictionary over linear find in hot paths
- Pool frequent spawn/despawn if it becomes hot

## Autoloads

- Only true globals (save, audio, event bus)
- No scene-node references stored forever
- Soft-studio-sim today: prefer existing `main` + `game_state` patterns over new autoloads unless necessary

## Anti-patterns

- Untyped GDScript
- `$Path` every frame
- God-autoload dumping ground
- Synchronous request/response via signals
- Dicts for structured data when a `Resource` fits
- Forgetting `queue_free` / orphan nodes

## Version note

This project targets **Godot 4**. Prefer APIs confirmed in-repo or Godot 4 docs; do not invent Godot 3-only patterns (`yield`, old particle nodes, etc.).
