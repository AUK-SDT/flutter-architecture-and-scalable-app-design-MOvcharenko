/// Base class for all use cases in the domain layer
/// 
/// Use cases represent single business operations and are the entry
/// point to the domain layer from the presentation layer.
/// 
/// Type parameters:
/// - [Type]: The return type of the use case
/// - [Params]: The parameters required by the use case
abstract class UseCase<Type, Params> {
  /// Executes the use case
  /// 
  /// Throws exceptions that should be caught by the presentation layer
  Future<Type> call(Params params);
}

/// Use case parameter when no parameters are needed
class NoParams {
  const NoParams();
}
