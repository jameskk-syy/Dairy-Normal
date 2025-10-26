import 'package:dairytenantapp/config/theme/colors.dart';
import 'package:dairytenantapp/core/presentation/navigation/navigation_container.dart';
import 'package:dairytenantapp/core/presentation/widgets/forms/login_form.dart';
import 'package:dairytenantapp/core/presentation/widgets/text/large_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injector_container.dart';
import '../../../../core/presentation/widgets/animations/spinkit.dart';
import '../../../../core/presentation/widgets/dialogs/snackbars.dart';
import '../../../../core/utils/utils.dart';
import '../bloc/login_cubit.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> formKey = GlobalKey();
  final userNameController = TextEditingController();
  final passwordController = TextEditingController();
  final resetPasswordController = TextEditingController();
  static bool _isLoading = false;
  late bool isLoggedIn;
  final FocusNode focusNodeEmail = FocusNode();
  final FocusNode focusNodePassword = FocusNode();

  @override
  Widget build(BuildContext context) {
    // InactivityService inactivityService =
    //     InactivityService(onTimeoutCallback: () => handleLogout(context));
    return MultiBlocProvider(
      providers: [
        BlocProvider<LoginCubit>(create: (context) => sl<LoginCubit>()),
        /*BlocProvider<TogglePasswordCubit>(
          create: (context) => sl<TogglePasswordCubit>(),
        ),*/
      ],
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state.uiState == UIState.success) {
            // Login successful, close the progress dialog
            // Navigator.pop(context);

            _toggleLoadingState();
            // Show success message
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const BottomNavigationContainer(),
              ),
            );
            showSnackbar(context, "Login Successful");
          } else if (state.uiState == UIState.error) {
            // Login failed, close the progress dialog
            _isLoading = false;
            final exception = state.exception;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.error,
              animType: AnimType.scale,
              title: 'Error Message',
              desc: exception,
              btnOkOnPress: () {},
            ).show();
          }
        },
        builder: (context, state) {
          return Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.lightColorScheme.primaryContainer,
                    AppColors.lightColorScheme.secondaryContainer,
                    AppColors.lightColorScheme.tertiaryContainer,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    LargeText(
                      text: "Emtech Dairy Tenant",
                      fontWeight: FontWeight.w700,
                      size: 35,
                    ),
                    Image.asset('assets/images/emt.png', height: 70),
                    loginForm(
                      context,
                      formKey,
                      userNameController,
                      passwordController,
                      resetPasswordController,
                      !state.isPasswordVisible,
                      () {
                        BlocProvider.of<LoginCubit>(context).obscurePassword(
                          !BlocProvider.of<LoginCubit>(
                            context,
                          ).state.isPasswordVisible,
                        );
                      },
                      !BlocProvider.of<LoginCubit>(
                            context,
                          ).state.isPasswordVisible
                          ? const Text(
                            "view",
                            style: TextStyle(color: AppColors.teal),
                          )
                          : const Text(
                            "hide",
                            style: TextStyle(color: AppColors.teal),
                          ),
                      state.uiState == UIState.loading
                          ? spinKit()
                          : const Text(
                            "Sign In",
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 18,
                            ),
                          ),
                      () {
                        if (formKey.currentState!.validate()) {
                          _isLoading = !_isLoading;
                          login(context);
                        } else {
                          showSnackbar(context, "All fields are required");
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  login(BuildContext context) {
    final email = userNameController.text.trim();
    final password = passwordController.text.trim();
    hideKeyboard(context);
    /*showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );*/
    context.read<LoginCubit>().login(email, password);
  }

  void _toggleLoadingState() {
    _isLoading = !_isLoading;
  }

  void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }
}
