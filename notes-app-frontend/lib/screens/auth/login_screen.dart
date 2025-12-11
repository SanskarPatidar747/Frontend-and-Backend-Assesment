// LOGIN SCREEN - FULLY FIXED (Opacity 0-1 safe)
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  
  late AnimationController _bgAnimationController;
  late AnimationController _formAnimationController;
  late Animation<double> _bgAnimation;
  late Animation<Offset> _formSlideAnimation;
  late Animation<double> _formScaleAnimation;
  late Animation<double> _opacityAnimation; // FIXED: Safe opacity

  @override
  void initState() {
    super.initState();
    
    _bgAnimationController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _formAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _bgAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bgAnimationController, curve: Curves.easeInOut),
    );
    
    _formSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _formAnimationController,
      curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
    ));
    
    _formScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _formAnimationController,
      curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
    ));
    
    // FIXED: Safe opacity animation (0.0 to 1.0 only)
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _formAnimationController,
        curve: const Interval(0.1, 0.9, curve: Curves.easeOut),
      ),
    );
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _formAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _bgAnimationController.dispose();
    _formAnimationController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = AuthProvider();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      setState(() {
        _errorMessage = authProvider.error ?? 'Login failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          AnimatedBuilder(
            animation: _bgAnimation,
            builder: (context, child) {
              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(
                      _bgAnimation.value * 0.5 - 0.5,
                      _bgAnimation.value * 0.3 - 0.3,
                    ),
                    colors: [
                      Colors.blue.shade50,
                      Colors.purple.shade50,
                      Colors.pink.shade50,
                      Colors.orange.shade50,
                    ],
                  ),
                ),
              );
            },
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                children: [
                  // Logo & Title - FIXED opacity
                  AnimatedBuilder(
                    animation: _formAnimationController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, 20 * (1 - _formScaleAnimation.value)),
                        child: Opacity(
                          // FIXED: Use safe _opacityAnimation.value (always 0.0-1.0)
                          opacity: _opacityAnimation.value.clamp(0.0, 1.0),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.blue.shade400, Colors.purple.shade400],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.3),
                                      blurRadius: 40,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.note_alt, size: 60, color: Colors.white),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Notes App',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Welcome back!',
                                style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 60),
                  
                  // Form Card - FIXED opacity
                  AnimatedBuilder(
                    animation: Listenable.merge([_formSlideAnimation, _formScaleAnimation, _opacityAnimation]),
                    builder: (context, child) {
                      return SlideTransition(
                        position: _formSlideAnimation,
                        child: Transform.scale(
                          scale: _formScaleAnimation.value,
                          child: Opacity(
                            // FIXED: Safe opacity clamp
                            opacity: _opacityAnimation.value.clamp(0.0, 1.0),
                            child: Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.white.withOpacity(0.95), Colors.white.withOpacity(0.85)],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: Colors.white.withOpacity(0.4)),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 40, offset: const Offset(0, 20)),
                                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Welcome Back',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.black87),
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Sign in to your account', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                                  const SizedBox(height: 36),
                                  
                                  _buildGlassInputField(_emailController, 'Email Address', Icons.email_outlined, TextInputType.emailAddress),
                                  const SizedBox(height: 20),
                                  _buildGlassInputField(_passwordController, 'Password', Icons.lock_outline, null, true),
                                  
                                  if (_errorMessage != null) ...[
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                                      child: Row(children: [
                                        Icon(Icons.error_outline, color: Colors.red.shade600, size: 20),
                                        const SizedBox(width: 12),
                                        Expanded(child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade700, fontSize: 14))),
                                      ]),
                                    ),
                                  ],
                                  
                                  const SizedBox(height: 32),
                                  GestureDetector(
                                    onTap: _isLoading ? null : _handleLogin,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      height: 60,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [Colors.black, Color(0xFF1A1A1A)]),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 12))],
                                      ),
                                      child: _isLoading
                                          ? const Center(child: SizedBox(height: 28, width: 28, child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))))
                                          : const Center(child: Text('🚀 Sign In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white))),
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Don\'t have an account? ', style: TextStyle(color: Colors.grey[600], fontSize: 15)),
                                      GestureDetector(
                                        onTap: () => Navigator.of(context).pushNamed('/signup'),
                                        child: const Text('Create one', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 15)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassInputField(TextEditingController controller, String hint, IconData icon, TextInputType? keyboardType, [bool obscureText = false]) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[500], fontSize: 16),
          prefixIcon: Icon(icon, color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          filled: true,
          fillColor: Colors.transparent,
        ),
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: Colors.black87),
      ),
    );
  }
}
