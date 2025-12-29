import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  bool isLogin = true;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController goalCtrl = TextEditingController();

  bool loading = false;
  String? firebaseError;

  final Color primaryColor = const Color(0xFF6366F1);

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    goalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            color: Colors.white,
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Image.asset(
                      'assets/images/fitness_logo.png',
                      width: 80,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Fitness Log',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 28),

                    /// TABS
                    Container(
                      padding: const EdgeInsets.all(5),
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _tabButton("Connexion", true),
                          _tabButton("Inscription", false),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// EMAIL
                    _inputField(
                      controller: emailCtrl,
                      label: "Email",
                      hint: "Votre email",
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Email requis";
                        if (!v.contains('@')) return "Email invalide";
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    /// PASSWORD
                    _inputField(
                      controller: passCtrl,
                      label: "Mot de passe",
                      hint: "Votre mot de passe",
                      obscure: true,
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Mot de passe requis";
                        if (v.length < 6) return "Minimum 6 caractères";
                        return null;
                      },
                    ),

                    /// GOAL (INSCRIPTION SEULEMENT)
                    if (!isLogin) ...[
                      const SizedBox(height: 16),
                      _inputField(
                        controller: goalCtrl,
                        label: "Objectif",
                        hint: "Ex : 500 kcal ou 30 min",
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return "Objectif requis";
                          }
                          return null;
                        },
                      ),
                    ],

                    const SizedBox(height: 12),

                    if (firebaseError != null)
                      Text(
                        firebaseError!,
                        style: const TextStyle(color: Colors.red),
                      ),

                    const SizedBox(height: 24),

                    /// BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: loading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton.icon(
                              icon: Icon(
                                isLogin ? Icons.login : Icons.person_add,
                                color: Colors.white,
                              ),
                              label: Text(
                                isLogin
                                    ? "Se connecter"
                                    : "Créer un compte",
                                style: const TextStyle(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF6366F1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () async {
                                setState(() => firebaseError = null);

                                if (!_formKey.currentState!.validate()) return;

                                setState(() => loading = true);

                                String? error;
                                if (isLogin) {
                                  error = await ref.read(authProvider.notifier).signIn(
                                    emailCtrl.text.trim(),
                                    passCtrl.text.trim(),
                                  );
                                } else {
                                  error = await ref.read(authProvider.notifier).signUp(
                                    emailCtrl.text.trim(),
                                    passCtrl.text.trim(),
                                    goalCtrl.text.trim(),
                                  );
                                }

                                setState(() => loading = false);

                                if (error != null) {
                                  setState(() => firebaseError = error);
                                }
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String title, bool loginTab) {
    final bool active = isLogin == loginTab;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isLogin = loginTab;
            firebaseError = null;
          });
        },
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: active ? primaryColor : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
