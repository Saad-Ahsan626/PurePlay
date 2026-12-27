import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/video.dart';
import '../repositories/video_repository.dart';

class GetVideos extends UseCaseWithoutParams<List<Video>> {
  const GetVideos(this._repository);

  final VideoRepository _repository;

  @override
  ResultFuture<List<Video>> call() => _repository.getVideos();
}
