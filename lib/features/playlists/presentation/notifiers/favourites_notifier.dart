import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../../di/playlists_providers.dart';
import '../../domain/entities/favourite_kind.dart';
import '../../domain/entities/saved_item.dart';
import '../../domain/usecases/get_favourites.dart';
import '../../domain/usecases/save_favourites.dart';
import 'saved_list_notifier.dart';

/// Newest first.
final favouritesProvider =
    AsyncNotifierProvider.family<
      FavouritesNotifier,
      List<SavedItem>,
      FavouriteKind
    >(FavouritesNotifier.new);

/// Lets each row check its own id without going through the whole list.
final favouriteIdsProvider = Provider.family<Set<int>, FavouriteKind>(
  (ref, kind) => {
    for (final item in ref.watch(favouritesProvider(kind)).value ?? const [])
      item.id,
  },
);

class FavouritesNotifier extends SavedListNotifier<SavedItem> {
  FavouritesNotifier(this.kind);

  final FavouriteKind kind;

  @override
  ResultFuture<List<SavedItem>> read() =>
      ref.watch(getFavouritesProvider).call(GetFavouritesParams(kind: kind));

  @override
  ResultFuture<Unit> save(List<SavedItem> list) => ref
      .read(saveFavouritesProvider)
      .call(SaveFavouritesParams(kind: kind, items: list));

  Future<void> toggle(SavedItem item) => change((now) {
    final others = [
      for (final other in now)
        if (other.id != item.id) other,
    ];
    return others.length < now.length ? others : [item, ...now];
  });

  Future<void> removeAll(Set<int> ids) => change(
    (now) => [
      for (final item in now)
        if (!ids.contains(item.id)) item,
    ],
  );

  Future<void> relink(SavedItemFinder finder) => change(
    (now) =>
        finder.relink(now, itemOf: (item) => item, moveTo: (_, item) => item),
  );
}
