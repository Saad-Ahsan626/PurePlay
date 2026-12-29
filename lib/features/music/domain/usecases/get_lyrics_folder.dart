import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/lyrics_repository.dart';

class GetLyricsFolder extends UseCaseWithoutParams<Option<String>> {
  const GetLyricsFolder(this._repository);

  final LyricsRepository _repository;

  @override
  ResultFuture<Option<String>> call() => _repository.getFolder();
}
