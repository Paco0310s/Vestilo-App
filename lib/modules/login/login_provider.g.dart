// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(login)
const loginProvider = LoginFamily._();

final class LoginProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  const LoginProvider._({
    required LoginFamily super.from,
    required (BuildContext, String, String) super.argument,
  }) : super(
         retry: null,
         name: r'loginProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$loginHash();

  @override
  String toString() {
    return r'loginProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as (BuildContext, String, String);
    return login(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is LoginProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$loginHash() => r'90d865c36a8846498d2b2d74ed875af8e1b10502';

final class LoginFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<void>,
          (BuildContext, String, String)
        > {
  const LoginFamily._()
    : super(
        retry: null,
        name: r'loginProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LoginProvider call(
    BuildContext context,
    String emailOrPhone,
    String password,
  ) => LoginProvider._(argument: (context, emailOrPhone, password), from: this);

  @override
  String toString() => r'loginProvider';
}

@ProviderFor(LoginLoading)
const loginLoadingProvider = LoginLoadingProvider._();

final class LoginLoadingProvider extends $NotifierProvider<LoginLoading, bool> {
  const LoginLoadingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loginLoadingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loginLoadingHash();

  @$internal
  @override
  LoginLoading create() => LoginLoading();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$loginLoadingHash() => r'd64e7343a3e3c01dfbf7a121f18440d7e46a1e97';

abstract class _$LoginLoading extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
