import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/home_data.dart';

/// Source of the data the Home screen displays.
abstract class HomeRepository {
  Future<Either<Failure, HomeData>> getHomeData();
}
