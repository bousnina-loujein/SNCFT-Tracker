import 'package:flutter/material.dart';
import 'package:dio/dio.dart'; // ✅ needed for DioException
import 'package:url_launcher/url_launcher.dart'; // ✅ for external links
import '../../constants/app_colors.dart';

// l10n
import '../../l10n/app_localizations.dart';

// services
import '../../services/token_store.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late List<Animation<Offset>> _slideAnimations;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late final TokenStore _tokens;
  late final ApiClient _api;
  late final AuthService _auth;

  String _role = 'user'; // default role
  bool _loading = false;

  // 👇 new: password visibility state
  bool _obscurePassword = true;

  static final Uri _googleHttps = Uri.parse('https://accounts.google.com/');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is String && (args == 'admin' || args == 'user')) {
      _role = args;
    }
  }

  @override
  void initState() {
    super.initState();

    _tokens = TokenStore();
    _api = ApiClient(_tokens); // has LogInterceptor
    _auth = AuthService(_api, _tokens);

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnimations = List.generate(5, (index) {
      final start = index * 0.1;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Interval(start, start + 0.4, curve: Curves.easeOut),
      ));
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final emailOrUser = _emailController.text.trim();
    final pass = _passwordController.text.trim();

    if (emailOrUser.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email/username and password')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await _auth.login(
        usernameOrEmail: emailOrUser,
        password: pass,
      );

      final role = (user['role'] ?? _role).toString();

      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushNamed(context, '/admin-dashboard');
      } else {
        Navigator.pushNamed(context, '/dashboard'); // ✅ go to Dashboard
      }
    } on DioException catch (e) {
      String msg = 'Login failed';
      if (e.response?.data is Map && (e.response?.data['message']) != null) {
        final m = e.response!.data['message'];
        msg = m is List ? m.join(', ') : m.toString();
      } else if (e.response?.statusCode != null) {
        msg = 'Login failed (${e.response!.statusCode})';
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

  Future<void> _openFacebook() async {
    final fbApp = Uri.parse('fb://facewebmodal/f?href=https://www.facebook.com/login');
    if (await canLaunchUrl(fbApp)) {
      await launchUrl(fbApp, mode: LaunchMode.externalApplication);
      return;
    }
    await launchUrl(
      Uri.parse('https://www.facebook.com/login'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _openGoogle() async {
    if (await canLaunchUrl(_googleHttps)) {
      final ok = await launchUrl(_googleHttps, mode: LaunchMode.externalApplication);
      if (ok) return;
    }
    final okInApp = await launchUrl(_googleHttps, mode: LaunchMode.inAppBrowserView);
    if (okInApp) return;

    final chromeScheme = Uri.parse('googlechrome://navigate?url=https://accounts.google.com/');
    if (await canLaunchUrl(chromeScheme)) {
      final ok = await launchUrl(chromeScheme, mode: LaunchMode.externalApplication);
      if (ok) return;
    }

    final chromeIntent = Uri.parse(
        'intent://accounts.google.com/#Intent;scheme=https;package=com.android.chrome;end');
    if (await canLaunchUrl(chromeIntent)) {
      final ok = await launchUrl(chromeIntent, mode: LaunchMode.externalApplication);
      if (ok) return;
    }

    final googleApp = Uri.parse('google://');
    if (await canLaunchUrl(googleApp)) {
      final ok = await launchUrl(googleApp, mode: LaunchMode.externalApplication);
      if (ok) return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open Google')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Decorative shapes
          Positioned(
            top: -100,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(300),
                  topLeft: Radius.circular(300),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.4),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(300),
                ),
              ),
            ),
          ),

          // ← Back arrow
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

          // Content
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SingleChildScrollView(
                child: FadeTransition(
                  opacity: _fade,
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      SlideTransition(
                        position: _slideAnimations[0],
                        child: Text(
                          t.loginTitle, // "Login"
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SlideTransition(
                        position: _slideAnimations[1],
                        child: Text(
                          // keep role text dynamic; if you added keys like signInAsUser/Admin, you can switch here
                          "Sign in as $_role",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 40),
                      SlideTransition(
                        position: _slideAnimations[2],
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: "Email or username",
                              prefixIcon: Icon(Icons.email_outlined),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Password with show/hide toggle
                      SlideTransition(
                        position: _slideAnimations[2],
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              hintText: t.passwordHint, // "Password"
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                  color: Colors.grey[600],
                                ),
                                onPressed: () {
                                  setState(() => _obscurePassword = !_obscurePassword);
                                },
                                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SlideTransition(
                          position: _slideAnimations[3],
                          child: TextButton(
                            onPressed: () => Navigator.pushNamed(context, '/forgot'),
                            child: Text(t.forgotPassword),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Connexion button
                      SlideTransition(
                        position: _slideAnimations[3],
                        child: SizedBox(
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
                            onPressed: _loading ? null : _handleLogin,
                            child: _loading
                                ? const SizedBox(
                                    width: 22, height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(
                                    t.signInButton, // "Sign In" / "Connexion"
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                      Text(t.or),
                      const SizedBox(height: 10),

                      // Continue with Facebook
                      SlideTransition(
                        position: _slideAnimations[4],
                        child: GestureDetector(
                          onTap: _openFacebook,
                          child: Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1877F2),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.facebook, color: Colors.white),
                                  const SizedBox(width: 10),
                                  Text(
                                    t.continueWithFacebook,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Continue with Google
                      SlideTransition(
                        position: _slideAnimations[4],
                        child: GestureDetector(
                          onTap: _openGoogle,
                          child: Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEA4335),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.g_mobiledata, color: Colors.white),
                                  const SizedBox(width: 10),
                                  Text(
                                    t.continueWithGoogle,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                      SlideTransition(
                        position: _slideAnimations[4],
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(t.noAccount),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/signup'),
                              child: Text(t.signUp),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
