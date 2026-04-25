import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/features/auth/logic/auth_cubit.dart';
import 'package:admin_dashboard/features/auth/logic/auth_state.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().signIn(
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.go(AppConstants.dashboardRoute);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.error,
              ),
            );
          }
        },
        child: Row(
          children: [
            // Left branding panel
            Expanded(
              flex: 5,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F1729), Color(0xFF0A0E1A)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _GridPainter()),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 72.w,
                            height: 72.w,
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: AppTheme.primary.withOpacity(0.3)),
                            ),
                            child: Icon(Icons.hotel_rounded,
                                color: AppTheme.primary, size: 36.sp),
                          ),
                          SizedBox(height: 24.h),
                          Text(
                            'HotelAdmin',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'نظام إدارة الحجوزات الفندقية',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 15.sp,
                            ),
                          ),
                          SizedBox(height: 60.h),
                          _StatBadge(label: 'Cities', icon: Icons.location_city),
                          SizedBox(height: 16.h),
                          _StatBadge(label: 'Hotels', icon: Icons.hotel),
                          SizedBox(height: 16.h),
                          _StatBadge(label: 'Rooms', icon: Icons.bed_rounded),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Right login form
            Expanded(
              flex: 4,
              child: Container(
                color: AppTheme.surface,
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(maxWidth: 420.w),
                    padding: EdgeInsets.all(48.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مرحباً بعودتك',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'سجّل دخولك إلى حساب الإدارة',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 14.sp),
                          ),
                          SizedBox(height: 40.h),
                          Text('البريد الإلكتروني',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500)),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: AppTheme.textPrimary),
                            decoration: const InputDecoration(
                              hintText: 'admin@example.com',
                              prefixIcon: Icon(Icons.email_outlined,
                                  color: AppTheme.textMuted),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'البريد الإلكتروني مطلوب';
                              if (!v.contains('@')) return 'البريد الإلكتروني غير صالح';
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),
                          Text('كلمة المرور',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500)),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _passCtrl,
                            obscureText: _obscurePass,
                            style: const TextStyle(color: AppTheme.textPrimary),
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock_outline,
                                  color: AppTheme.textMuted),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePass
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppTheme.textMuted,
                                ),
                                onPressed: () =>
                                    setState(() => _obscurePass = !_obscurePass),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
                              if (v.length < 6) return '6 أحرف على الأقل';
                              return null;
                            },
                            onFieldSubmitted: (_) => _submit(context),
                          ),
                          SizedBox(height: 32.h),
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, state) {
                              final isLoading = state is AuthLoading;
                              return SizedBox(
                                width: double.infinity,
                                height: 48.h,
                                child: ElevatedButton(
                                  onPressed:
                                      isLoading ? null : () => _submit(context),
                                  child: isLoading
                                      ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child: const CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('تسجيل الدخول'),
                                ),
                              );
                            },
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
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  const _StatBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240.w,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppTheme.card.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary, size: 20.sp),
          SizedBox(width: 12.w),
          Text(label,
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 14.sp)),
          const Spacer(),
          Container(
            width: 8.w,
            height: 8.w,
            decoration: const BoxDecoration(
              color: AppTheme.accent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A2035)
      ..strokeWidth = 1;
    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
