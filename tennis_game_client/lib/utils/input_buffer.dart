
class PendingInput {
  final int sequenceNumber;
  final Map<String, dynamic> input;
  final double dt;

  PendingInput({
    required this.sequenceNumber,
    required this.input,
    required this.dt,
  });
}

class InputBuffer {
  final List<PendingInput> _pending = [];

  void add(int sequenceNumber, Map<String, dynamic> input, double dt) {
    _pending.add(
      PendingInput(
        sequenceNumber: sequenceNumber,
        input: Map<String, dynamic>.from(input),
        dt: dt,
      ),
    );

    // Keep only last 120 pending inputs for safety
    if (_pending.length > 120) {
      _pending.removeAt(0);
    }
  }

  /// Remove all inputs with sequenceNumber <= lastProcessed.
  void discardUpTo(int lastProcessed) {
    _pending.removeWhere((e) => e.sequenceNumber <= lastProcessed);
  }

  List<PendingInput> get pendingInputs => List.unmodifiable(_pending);
}
