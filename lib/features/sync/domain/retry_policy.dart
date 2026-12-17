import 'dart:math';

/// How long to wait before trying a failed upload again: 2s, 4s, 8s... up to
/// [maxDelay]. It never gives up.
class RetryPolicy {
  const RetryPolicy({
    this.baseDelay = const Duration(seconds: 2),
    this.maxDelay = const Duration(minutes: 5),
    this.uploadTimeout = const Duration(seconds: 10),
  });

  final Duration baseDelay;
  final Duration maxDelay;
  final Duration uploadTimeout;

  Duration delayAfter(int attempts) {
    // The exponent is capped so the multiplication cannot overflow.
    final delay = baseDelay * pow(2, min(attempts - 1, 20)).toInt();
    return delay < maxDelay ? delay : maxDelay;
  }
}
