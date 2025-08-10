import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:vestilo_app/config/app_assets.dart';
import 'package:vestilo_app/functions/validations.dart';
import 'package:vestilo_app/modules/login/login_provider.dart';
import 'package:vestilo_app/utils/snackbar_util.dart';
import 'package:vestilo_app/widgets/app_button.dart';
import 'package:vestilo_app/widgets/app_password_field.dart';
import 'package:vestilo_app/widgets/app_text_field.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController emailOrPhoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(loginLoadingProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverAppBar(
              title: Text('Inicia sesión para continuar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Form(
                  key: formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: AbsorbPointer(
                    absorbing: isLoading,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Gap(30),
                        Image.asset(AppAssets.logoTransparent, width: MediaQuery.of(context).size.width, height: 200, fit: BoxFit.cover),
                        const Gap(30),
                        AppTextField(
                          controller: emailOrPhoneController,
                          text: 'Número de teléfono',
                          hintText: 'Ingresa tu número de teléfono',
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icon(Icons.phone),
                          validator: (value) => Validations.validatePhone(value),
                        ),
                        const Gap(10),
                        AppPasswordField(
                          controller: passwordController,
                          text: 'Contraseña',
                          hintText: 'Ingresa tu contraseña',
                          keyboardType: TextInputType.visiblePassword,
                          prefixIcon: Icon(Icons.lock),
                          validator: (value) => Validations.validatePassword(value),
                        ),
                        const Gap(40),
                        AppButton(
                          text: 'Iniciar sesión',
                          isLoading: isLoading,
                          onPressed: () {
                            if (formKey.currentState?.validate() ?? false) {
                              ref.read(loginProvider(context, emailOrPhoneController.text, passwordController.text));
                            } else {
                              SnackbarUtil.showError(context, 'Por favor, completa todos los campos');
                            }
                          },
                        ),
                        const Gap(20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
