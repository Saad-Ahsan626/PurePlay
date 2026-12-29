import 'package:fpdart/fpdart.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/equaliser.dart';
import '../../domain/repositories/equaliser_repository.dart';
import '../datasources/equaliser_data_source.dart';

class EqualiserRepositoryImpl implements EqualiserRepository {
  const EqualiserRepositoryImpl(this._source);

  final EqualiserDataSource _source;

  @override
  ResultFuture<Equaliser> getEqualiser() => guardMedia(
    _source.read,
    message: 'This phone has no equaliser that PurePlay can use',
  );

  @override
  ResultFuture<Unit> setEqualiser(Equaliser equaliser) => guardMedia(() async {
    await _source.set(equaliser);
    return unit;
  }, message: 'The equaliser could not be changed');
}
