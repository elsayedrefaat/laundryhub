import 'package:equatable/equatable.dart';

/// A promotional banner shown on the Home screen, sourced from the
/// `banners` table's currently-active, highest-priority row (if any).
class HomeBanner extends Equatable {
  const HomeBanner({required this.title, required this.subtitle});

  final String title;

  /// `null` when the banner row has no subtitle set.
  final String? subtitle;

  @override
  List<Object?> get props => [title, subtitle];
}
