import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/favourite_kind.dart';
import '../entities/saved_item.dart';
import '../repositories/saved_lists_repository.dart';

class SaveFavourites extends UseCaseWithParams<Unit, SaveFavouritesParams> {
  const SaveFavourites(this._repository);

  final SavedListsRepository _repository;

  @override
  ResultFuture<Unit> call(SaveFavouritesParams params) =>
      _repository.saveFavourites(params.kind, params.items);
}

class SaveFavouritesParams {
  const SaveFavouritesParams({required this.kind, required this.items});

  final FavouriteKind kind;
  final List<SavedItem> items;
}
