import '../components/player_component.dart';
import '../../utils/input_buffer.dart';

/// Handles applying local prediction inputs and replaying buffered inputs
/// after reconciliation. Movement rules mirror the server-side logic.
class PredictionSystem {
  void applyInputToPlayer(
    PlayerComponent player,
    Map<String, dynamic> input,
    double dt,
  ) {
    // Delegate to the existing local movement logic on the player.
    // PlayerComponent.applyInput sets velocities and horizontal movement;
    // PlayerComponent.update will apply gravity and timers.
    player.applyInput(input, dt);
  }

  void replayInputs(PlayerComponent player, Iterable<PendingInput> inputs) {
    for (final pending in inputs) {
      player.applyInput(pending.input, pending.dt);
    }
  }
}

