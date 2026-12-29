import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/media_sort.dart';
import '../../domain/entities/video.dart';
import 'videos_notifier.dart';

class VideoListState {
  const VideoListState({this.query = '', this.sort = MediaSort.newest});

  final String query;
  final MediaSort sort;

  VideoListState copyWith({String? query, MediaSort? sort}) =>
      VideoListState(query: query ?? this.query, sort: sort ?? this.sort);
}

final videoListProvider =
    NotifierProvider.autoDispose<VideoListNotifier, VideoListState>(
      VideoListNotifier.new,
    );

class VideoListNotifier extends Notifier<VideoListState> {
  @override
  VideoListState build() => const VideoListState();

  void search(String query) => state = state.copyWith(query: query);

  void sortBy(MediaSort sort) => state = state.copyWith(sort: sort);
}

final videoListRowsProvider = Provider.autoDispose<List<Video>>((ref) {
  final videos = ref.watch(shownVideosProvider).value ?? const <Video>[];
  final options = ref.watch(videoListProvider);
  return searchAndSort(
    videos,
    query: options.query,
    sort: options.sort,
    name: (video) => video.name,
    searchText: (video) => '${video.name} ${video.folder}',
    addedAt: (video) => video.addedAt,
    duration: (video) => video.duration,
  );
});
