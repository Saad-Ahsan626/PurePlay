import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/favourite_kind.dart';
import '../entities/saved_item.dart';
import '../repositories/saved_lists_repository.dart';

class GetFavourites
    extends UseCaseWithParams<List<SavedItem>, GetFavouritesParams> {
  const GetFavourites(this._repository);

  final SavedListsRepository _repository;

  @override
  ResultFuture<List<SavedItem>> call(GetFavouritesParams params) =>
      _repository.getFavourites(params.kind);
}

class GetFavouritesParams {
  const GetFavouritesParams({required this.kind});

  final FavouriteKind kind;
}
