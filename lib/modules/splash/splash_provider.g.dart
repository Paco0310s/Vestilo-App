// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'splash_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(splash)
const splashProvider = SplashFamily._();

final class SplashProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  const SplashProvider._({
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
  const SplashFamily._()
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

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
