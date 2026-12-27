import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/media_access_data_source.dart';
import '../data/repositories/media_access_repository_impl.dart';
import '../domain/repositories/media_access_repository.dart';
import '../domain/usecases/check_media_access.dart';
import '../domain/usecases/open_access_settings.dart';
import '../domain/usecases/request_media_access.dart';

final mediaAccessRepositoryProvider = Provider<MediaAccessRepository>(
  (ref) => MediaAccessRepositoryImpl(MediaAccessDataSource()),
);

final checkMediaAccessProvider = Provider(
  (ref) => CheckMediaAccess(ref.watch(mediaAccessRepositoryProvider)),
);

final requestMediaAccessProvider = Provider(
  (ref) => RequestMediaAccess(ref.watch(mediaAccessRepositoryProvider)),
);

final openAccessSettingsProvider = Provider(
  (ref) => OpenAccessSettings(ref.watch(mediaAccessRepositoryProvider)),
);
