import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() =>
      _RegisterPageState();
}

class _RegisterPageState
    extends State<RegisterPage> {
  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  final confirmPasswordController =
      TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  Future<void> register() async {
    final email =
        emailController.text.trim();

    final password =
        passwordController.text.trim();

    final confirmPassword =
        confirmPasswordController.text
            .trim();

    if (!EmailValidator.validate(email)) {
      Fluttertoast.showToast(
        msg: "Email tidak valid",
      );
      return;
    }

    if (password.length < 6) {
      Fluttertoast.showToast(
        msg:
            "Password minimal 6 karakter",
      );
      return;
    }

    if (password != confirmPassword) {
      Fluttertoast.showToast(
        msg: "Password tidak sama",
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      Fluttertoast.showToast(
        msg: "Registrasi berhasil",
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      Fluttertoast.showToast(
        msg:
            e.message ??
            "Registrasi gagal",
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildTextField({
    required TextEditingController
        controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isConfirm = false,
  }) {
    return Container(
      margin:
          const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(
              0.08,
            ),
            blurRadius: 12,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword
            ? (isConfirm
                ? obscureConfirmPassword
                : obscurePassword)
            : false,
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(icon),
          hintText: hint,
          suffixIcon: isPassword
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      if (isConfirm) {
                        obscureConfirmPassword =
                            !obscureConfirmPassword;
                      } else {
                        obscurePassword =
                            !obscurePassword;
                      }
                    });
                  },
                  icon: Icon(
                    isConfirm
                        ? (obscureConfirmPassword
                            ? Icons
                                .visibility_off
                            : Icons
                                .visibility)
                        : (obscurePassword
                            ? Icons
                                .visibility_off
                            : Icons
                                .visibility),
                  ),
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(
            vertical: 20,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController
        .dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 24,
          ),
          child: Column(
            children: [
              const SizedBox(height: 20),

              const Icon(
                Icons.person_add_alt_1,
                size: 90,
                color: Color(0xFF4F46E5),
              ),

              const SizedBox(height: 20),

              const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Daftar untuk mulai menggunakan aplikasi",
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  color:
                      Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 40),

              buildTextField(
                controller:
                    emailController,
                hint:
                    "Masukkan Email",
                icon:
                    Icons.email_outlined,
              ),

              buildTextField(
                controller:
                    passwordController,
                hint:
                    "Masukkan Password",
                icon:
                    Icons.lock_outline,
                isPassword: true,
              ),

              buildTextField(
                controller:
                    confirmPasswordController,
                hint:
                    "Konfirmasi Password",
                icon:
                    Icons.lock_outline,
                isPassword: true,
                isConfirm: true,
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed:
                      isLoading
                          ? null
                          : register,
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        const Color(
                      0xFF4F46E5,
                    ),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        18,
                      ),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color:
                              Colors
                                  .white,
                        )
                      : const Text(
                          "Daftar",
                          style:
                              TextStyle(
                            color:
                                Colors
                                    .white,
                            fontSize:
                                18,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}