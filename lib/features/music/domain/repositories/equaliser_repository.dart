import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/equaliser.dart';

abstract interface class EqualiserRepository {
  ResultFuture<Equaliser> getEqualiser();

  /// Can be heard at once, and is kept for next time.
  ResultFuture<Unit> setEqualiser(Equaliser equaliser);
}
