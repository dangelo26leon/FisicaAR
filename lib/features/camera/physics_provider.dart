import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'physics_engine.dart';

/// Estado mutable de la física
class PhysicsStateNotifier extends Notifier<PhysicsState> {
  @override
  PhysicsState build() => const PhysicsState();

  void setAngle(double angle) {
    state = state.copyWith(angle: angle.clamp(0, 45));
  }

  void setMass(double mass) {
    state = state.copyWith(mass: mass.clamp(0.1, 5.0));
  }

  void setFriction(double friction) {
    state = state.copyWith(friction: friction.clamp(0, 0.5));
  }

  void reset() {
    state = const PhysicsState();
  }
}

/// Provider global del estado físico
final physicsProvider =
    NotifierProvider<PhysicsStateNotifier, PhysicsState>(PhysicsStateNotifier.new);
