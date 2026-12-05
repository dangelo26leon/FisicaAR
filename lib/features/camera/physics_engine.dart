import 'dart:math' as math;

/// Estado físico de la simulación
class PhysicsState {
  // --- Ángulo en grados (0-45) ---
  double angle;    // θ en grados (0-45)

  /// Masa en kg (0.1-5.0)
  double mass;     // m en kg (0.1-5.0)

  /// Coeficiente de rozamiento (0-0.5)
  double friction; // μ (0-0.5)

  PhysicsState({
    this.angle = 30,
    this.mass = 1.0,
    this.friction = 0.25,
  });

  PhysicsState copyWith({
    double? angle,
    double? mass,
    double? friction,
  }) {
    return PhysicsState(
      angle: angle ?? this.angle,
      mass: mass ?? this.mass,
      friction: friction ?? this.friction,
    );
  }

  // --- Constantes físicas ---
  static const double g = 9.8; // Gravedad m/s²

  // --- Ángulo en radianes ---
  double get angleRad => angle * math.pi / 180;

  // --- Fuerza de peso: W = m × g ---
  double get weightForce => mass * g;

  // --- Fuerza normal: N = m × g × cos(θ) ---
  double get normalForce => mass * g * math.cos(angleRad);

  // --- Fuerza de fricción: f = μ × N ---
  double get frictionForce => friction * normalForce;

  // --- Componente del peso paralelo: W∥ = m × g × sin(θ) ---
  double get weightParallel => mass * g * math.sin(angleRad);

  // --- Fuerza neta: F = W∥ - f ---
  double get netForce => weightParallel - frictionForce;

  // --- Aceleración: a = F / m = g×sin(θ) - μ×g×cos(θ) ---
  double get acceleration => netForce / mass;

  // --- ¿Se mueve el cubo? ---
  bool get isMoving => netForce > 0;

  // --- Velocidad después de t segundos (simplificado) ---
  double velocityAt(double time) => math.max(0, acceleration * time);

  @override
  String toString() =>
      'PhysicsState(angle: $angle°, mass: $mass kg, μ: $friction)';
}
