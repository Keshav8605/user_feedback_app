import 'package:fpdart/fpdart.dart';

import '../errors/failures.dart';

/// Convenience type alias for asynchronous operations returning a [Failure] or [T].
typedef FutureEither<T> = Future<Either<Failure, T>>;

/// Convenience type alias for synchronous operations returning a [Failure] or [T].
typedef EitherResult<T> = Either<Failure, T>;
