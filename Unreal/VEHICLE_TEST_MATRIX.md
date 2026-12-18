# Kurdish Life — vehicle preview test matrix

Use this checklist only after the project opens and the Win64 Development Editor target builds with Unreal Engine 5.4. These are manual Play In Editor checks; repository source inspection does not count as passing them.

## Test setup

1. Open the project in Unreal Engine 5.4 and create or open the preview level described in [README.md](README.md).
2. Place a `KurdishLifeVehiclePawn` on a clear, flat section of road.
3. Ensure its root `CarBody` mesh has collision enabled and the test wall/building uses a blocking collision response.
4. Possess the vehicle from a PlayerController or Blueprint. The pawn does not implement automatic entry/exit.
5. Record the engine version, build result and any Output Log errors with the test notes.

## Manual regression matrix

| Case | Action | Expected result | Result |
|---|---|---|---|
| Forward acceleration | Hold W on clear ground | Speed increases smoothly and remains within MaxForwardSpeed | Not run |
| Reverse acceleration | Hold S on clear ground | Speed moves in reverse and remains within MaxReverseSpeed | Not run |
| Steering forward | Hold W and tap A/D | Heading changes in the expected direction | Not run |
| Steering reverse | Hold S and tap A/D | Steering follows the documented reverse-travel behavior | Not run |
| Brake | Accelerate, then hold Space | Speed interpolates toward zero | Not run |
| Coast | Release W/S while moving | Speed decays using CoastingInterpSpeed | Not run |
| Blocking collision | Drive slowly into a blocking wall | Sweep reports a blocking hit; speed and throttle are cleared | Not run |
| Held throttle at wall | Keep W held after the blocking hit | Pawn remains stopped; it does not repeatedly push into the wall | Not run |
| Throttle re-arm | Release W fully, then press W again | Throttle latch clears and forward movement can resume | Not run |
| Reverse after collision | Release throttle, then press S | Reverse movement can resume after the release | Not run |
| Possession removal | Unpossess while moving | Throttle, steering, brake and speed state are cleared | Not run |
| Repossession | Possess again and provide fresh input | New input controls the pawn without stale movement | Not run |
| Camera | Move mouse and gamepad right stick while possessed | Follow camera responds; pitch and yaw remain usable | Not run |
| Frame-rate variation | Repeat acceleration/braking at different frame rates | Handling remains reasonably consistent | Not run |


| City-builder collision | Place the vehicle beside a generated building and drive toward it at low speed | Generated building instance blocks the vehicle; inspect the generated ISM component collision if it does not | Not run |
| Road clearance | Place the vehicle on a road section and start PIE | Vehicle does not begin embedded in the road; ground/road surfaces support the intended test placement | Not run |
| Walkable sidewalks | Walk the character across road/sidewalk boundaries | Character capsule is not blocked by visual-only parts; any intended curb collision is documented | Not run |

## Important interpretation

The current pawn is a kinematic placeholder: it moves its actor with a swept offset and uses a static mesh body. It is not a Chaos/Wheeled Vehicle implementation. A blocking-hit response depends on the actual mesh collision settings and obstacle collision channels. A source-preflight workflow cannot prove any row in this matrix.

Do not mark a case passed without running it in Unreal Engine 5.4 PIE. If collision never blocks, inspect the root mesh collision preset and the obstacle's response before changing movement code. If possession is unavailable, implement and test the PlayerController/Blueprint handoff separately; do not describe vehicle entry/exit as implemented.
