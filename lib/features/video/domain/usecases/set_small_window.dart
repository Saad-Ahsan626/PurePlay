import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/screen_repository.dart';

class SetSmallWindow extends UseCaseWithParams<Unit, SetSmallWindowParams> {
  const SetSmallWindow(this._repository);

  final ScreenRepository _repository;

  @override
  ResultFuture<Unit> call(SetSmallWindowParams params) =>
      _repository.setSmallWindow(
        width: params.width,
        height: params.height,
        whenLeaving: params.whenLeaving,
      );
}

class SetSmallWindowParams {
  const SetSmallWindowParams({
    required this.width,
    required this.height,
    required this.whenLeaving,
  });

  final int width;
  final int height;
  final bool whenLeaving;
}
