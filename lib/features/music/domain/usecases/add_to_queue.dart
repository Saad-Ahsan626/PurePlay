import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/song.dart';
import '../repositories/player_repository.dart';

class AddToQueue extends UseCaseWithParams<Unit, AddToQueueParams> {
  const AddToQueue(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call(AddToQueueParams params) =>
      _repository.addToQueue(params.song, next: params.next);
}

class AddToQueueParams {
  const AddToQueueParams({required this.song, required this.next});

  final Song song;

  /// After the current song, instead of at the end.
  final bool next;
}
