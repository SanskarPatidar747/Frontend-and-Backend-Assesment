// SIGNUP SCREEN - FULLY FIXED (Named parameters + textCapitalization fixed)
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  
  late AnimationController _bgAnimationController;
  late AnimationController _formAnimationController;
  late Animation<double> _bgAnimation;
  late Animation<Offset> _formSlideAnimation;
  late Animation<double> _formScaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    
    _bgAnimationController = AnimationController(duration: const Duration(seconds: 10), vsync: this)..repeat();
    _formAnimationController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);
    
    _bgAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _bgAnimationController, curve: Curves.easeInOut));
    _formSlideAnimation = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(CurvedAnimation(parent: _formAnimationController, curve: const Interval(0.2, 1.0, curve: Curves.elasticOut)));
    _formScaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(CurvedAnimation(parent: _formAnimationController, curve: const Interval(0.0, 0.8, curve: Curves.elasticOut)));
    
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _formAnimationController, curve: const Interval(0.1, 0.9, curve: Curves.easeOut)));
    
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _formAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _bgAnimationController.dispose();
    _formAnimationController.dispose();
    super.dispose();
  }

  void _handleSignup() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.isEmpty || _fullNameController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = AuthProvider();
    final success = await authProvider.signup(_emailController.text.trim(), _passwordController.text, _fullNameController.text.trim());

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      setState(() => _errorMessage = authProvider.error ?? 'Signup failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgAnimation,
            builder: (context, child) => Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(_bgAnimation.value * 0.6 - 0.3, _bgAnimation.value * 0.4 - 0.2),
                  colors: [Colors.purple.shade50, Colors.pink.shade50, Colors.orange.shade50, Colors.yellow.shade50],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _formAnimationController,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, 30 * (1 - _formScaleAnimation.value)),
                      child: Opacity(
                        opacity: _opacityAnimation.value.clamp(0.0, 1.0),
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Colors.pink, Colors.orange]),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.pink.withOpacity(0.4), blurRadius: 50)],
                            ),
                            child: const Icon(Icons.person_add, size: 64, color: Colors.white),
                          ),
                          const SizedBox(height: 28),
                          const Text('Notes App', textAlign: TextAlign.center, style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.black87)),
                          const SizedBox(height: 8),
                          Text('Create your account', style: TextStyle(fontSize: 20, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),
                  
                  AnimatedBuilder(
                    animation: Listenable.merge([_formSlideAnimation, _formScaleAnimation, _opacityAnimation]),
                    builder: (context, child) => SlideTransition(
                      position: _formSlideAnimation,
                      child: Transform.scale(
                        scale: _formScaleAnimation.value,
                        child: Opacity(
                          opacity: _opacityAnimation.value.clamp(0.0, 1.0),
                          child: Container(
                            padding: const EdgeInsets.all(36),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.white.withOpacity(0.95), Colors.white.withOpacity(0.85)]),
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(color: Colors.white.withOpacity(0.4)),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 50, offset: const Offset(0, 25)),
                                BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 25, offset: const Offset(0, 12)),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('Create Account', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.black87)),
                                const SizedBox(height: 8),
                                Text('Join us today!', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: Colors.grey[600])),
                                const SizedBox(height: 40),
                                
                                _buildGlassInputField(
                                  controller: _fullNameController,
                                  hint: 'Full Name',
                                  icon: Icons.person_outline,
                                  textCapitalization: TextCapitalization.words,
                                ),
                                const SizedBox(height: 20),
                                _buildGlassInputField(
                                  controller: _emailController,
                                  hint: 'Email Address',
                                  icon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                const SizedBox(height: 20),
                                _buildGlassInputField(
                                  controller: _passwordController,
                                  hint: 'Password',
                                  icon: Icons.lock_outline,
                                  obscureText: true,
                                ),
                                
                                if (_errorMessage != null) ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.red.shade200)),
                                    child: Row(children: [
                                      Icon(Icons.error_outline, color: Colors.red.shade600, size: 22),
                                      const SizedBox(width: 12),
                                      Expanded(child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade700, fontSize: 15))),
                                    ]),
                                  ),
                                ],
                                
                                const SizedBox(height: 36),
                                GestureDetector(
                                  onTap: _isLoading ? null : _handleSignup,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    height: 65,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [Colors.pink, Colors.orange]),
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [BoxShadow(color: Colors.pink.withOpacity(0.4), blurRadius: 30, offset: const Offset(0, 15))],
                                    ),
                                    child: _isLoading
                                        ? const Center(child: SizedBox(height: 30, width: 30, child: CircularProgressIndicator(strokeWidth: 3, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))))
                                        : const Center(child: Text('✨ Create Account', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white))),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Already have an account? ', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                                    GestureDetector(
                                      onTap: () => Navigator.of(context).pop(),
                                      child: const Text('Sign In', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 16)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FIXED: Using named parameters for clarity and to fix textCapitalization error
  Widget _buildGlassInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 25, offset: const Offset(0, 10))],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 17),
          prefixIcon: Icon(icon, color: Colors.grey[600], size: 24),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          filled: true,
          fillColor: Colors.transparent,
        ),
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black87),
      ),
    );
  }
}
