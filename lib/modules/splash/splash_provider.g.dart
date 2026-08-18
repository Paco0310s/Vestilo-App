// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'splash_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(splash)
final splashProvider = SplashFamily._();

final class SplashProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  SplashProvider._({
    required SplashFamily super.from,
    required BuildContext super.argument,
  }) : super(
         retry: null,
         name: r'splashProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$splashHash();

  @override
  String toString() {
    return r'splashProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as BuildContext;
    return splash(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SplashProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$splashHash() => r'736f96ba05ca814ff8f6cae23494b0d2e7f9f0c1';

final class SplashFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, BuildContext> {
  SplashFamily._()
    : super(
        retry: null,
        name: r'splashProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SplashProvider call(BuildContext context) =>
      SplashProvider._(argument: context, from: this);

  @override
  String toString() => r'splashProvider';
}
