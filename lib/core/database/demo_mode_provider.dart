import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Session-only sandbox flag for Mode Pamer (Showcase / Demo Mode).
///
/// While enabled, [appDatabaseProvider] switches to an isolated in-memory
/// SQLite database seeded with rich sample data so all inputs remain usable
/// and disappear automatically once the user exits Mode Pamer.
class DemoModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setEnabled(bool enabled) {
    state = enabled;
  }

  void toggle() {
    state = !state;
  }
}

final demoModeProvider = NotifierProvider<DemoModeNotifier, bool>(
  DemoModeNotifier.new,
);
