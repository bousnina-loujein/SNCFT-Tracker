import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../constants/app_colors.dart';
import '../../services/token_store.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  late final TokenStore _tokens;
  late final ApiClient _api;
  late final AuthService _auth;

  late AnimationController _controller;
  late Animation<double> _fade;
  late List<Animation<Offset>> _slides;
  bool _loading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void initState() {
    super.initState();
    _tokens = TokenStore();
    _api = ApiClient(_tokens); // has LogInterceptor enabled
    _auth = AuthService(_api, _tokens);

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slides = List.generate(
      5,
      (i) => Tween<Offset>(begin: const Offset(0, .25), end: Offset.zero).animate(
        CurvedAnimation(parent: _controller, curve: Interval(i * .1, i * .1 + .5, curve: Curves.easeOut)),
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _vName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Name is required';
    if (v.trim().length < 2) return 'Too short';
    return null;
  }

  String? _vEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\.\-]+$');
    if (!re.hasMatch(v.trim())) return 'Invalid email';
    return null;
  }

  String? _vPass(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  String? _vConfirm(String? v) {
    if (v == null || v.isEmpty) return 'Confirm your password';
    if (v != _passCtrl.text) return 'Passwords do not match';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await _auth.register(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        username: _nameCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created. Please sign in.')),
      );
      Navigator.pushReplacementNamed(context, '/signin');
    } on DioException catch (e) {
      String msg = 'Sign up failed';
      if (e.response?.data is Map && e.response?.data['message'] != null) {
        msg = e.response!.data['message'].toString();
      } else if (e.response?.statusCode != null) {
        msg = 'Sign up failed (${e.response!.statusCode})';
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _box({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.1), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -110, left: -90,
            child: Container(
              width: 300, height: 300,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(300), topLeft: Radius.circular(300)),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(.35),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(300)),
              ),
            ),
          ),

          // ← Return button (simple back arrow)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Material(
                color: Colors.white.withOpacity(0.7),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Back',
                ),
              ),
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SingleChildScrollView(
                child: FadeTransition(
                  opacity: _fade,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        SlideTransition(
                          position: _slides[0],
                          child: const Text(
                            "Create Account",
                            style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Name
                        SlideTransition(
                          position: _slides[1],
                          child: _box(
                            child: TextFormField(
                              controller: _nameCtrl,
                              validator: _vName,
                              decoration: const InputDecoration(
                                hintText: "Name",
                                prefixIcon: Icon(Icons.person_outline),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Email
                        SlideTransition(
                          position: _slides[2],
                          child: _box(
                            child: TextFormField(
                              controller: _emailCtrl,
                              validator: _vEmail,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: "Email",
                                prefixIcon: Icon(Icons.email_outlined),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Password
                        SlideTransition(
                          position: _slides[3],
                          child: _box(
                            child: TextFormField(
                              controller: _passCtrl,
                              validator: _vPass,
                              obscureText: _obscure1,
                              decoration: InputDecoration(
                                hintText: "Password",
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscure1 ? Icons.visibility : Icons.visibility_off),
                                  onPressed: () => setState(() => _obscure1 = !_obscure1),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Confirm Password
                        SlideTransition(
                          position: _slides[4],
                          child: _box(
                            child: TextFormField(
                              controller: _confirmCtrl,
                              validator: _vConfirm,
                              obscureText: _obscure2,
                              decoration: InputDecoration(
                                hintText: "Confirm password",
                                prefixIcon: const Icon(Icons.lock_reset_outlined),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscure2 ? Icons.visibility : Icons.visibility_off),
                                  onPressed: () => setState(() => _obscure2 = !_obscure2),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Confirmer button (replaces the "→" circle)
                        SizedBox(
                          width: 160,
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            onPressed: _loading ? null : _submit,
                            child: _loading
                                ? const SizedBox(
                                    width: 22, height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text(
                                    'Confirmer',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account?"),
                            TextButton(
                              onPressed: () => Navigator.pushReplacementNamed(context, '/signin'),
                              child: const Text("Sign in"),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
