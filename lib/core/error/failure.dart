import 'package:equatable/equatable.dart';

/// Base type for a recoverable failure surfaced from the domain or data
/// layers to the presentation layer.
///
/// [message] must always be safe to show directly to the user — error
/// states are expected to display it as-is, with no further translation.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// An unclassified failure — used where no more specific [Failure] subtype
/// exists yet for the error source in question.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong. Please try again.']);
}
