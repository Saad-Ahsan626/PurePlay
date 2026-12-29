import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/favourite_kind.dart';
import '../../domain/entities/saved_item.dart';
import '../notifiers/favourites_notifier.dart';

/// A heart that fills when the song or video is a favourite.
class FavouriteButton extends ConsumerWidget {
  const FavouriteButton({super.key, required this.kind, required this.item});

  final FavouriteKind kind;
  final SavedItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavourite = ref.watch(
      favouriteIdsProvider(kind).select((ids) => ids.contains(item.id)),
    );
    return IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      onPressed: () => ref.read(favouritesProvider(kind).notifier).toggle(item),
      icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
    );
  }
}
