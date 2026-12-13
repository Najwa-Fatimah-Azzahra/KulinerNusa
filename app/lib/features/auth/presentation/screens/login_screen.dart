import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/auth_header.dart';
import '../providers/auth_controller.dart';
import '../providers/auth_state.dart';
import '../widgets/auth_error_banner.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const String _kEmailHistoryKey = 'login_email_history';

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _emailFocusNode = FocusNode();
  List<String> _emailHistory = const [];

  @override
  void initState() {
    super.initState();
    _loadEmailHistory();
  }

  Future<void> _loadEmailHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_kEmailHistoryKey) ?? const [];
    if (mounted) {
      setState(() => _emailHistory = saved);
    }
  }

  Future<void> _saveEmailToHistory(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final current = List<String>.from(prefs.getStringList(_kEmailHistoryKey) ?? const []);
    current.removeWhere((e) => e.toLowerCase() == trimmed.toLowerCase());
    current.insert(0, trimmed);
    if (current.length > 5) {
      current.removeRange(5, current.length);
    }
    await prefs.setStringList(_kEmailHistoryKey, current);
    if (mounted) {
      setState(() => _emailHistory = current);
    }
  }

  Future<void> _removeEmailFromHistory(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<String>.from(_emailHistory)..remove(email);
    await prefs.setStringList(_kEmailHistoryKey, current);
    if (mounted) {
      setState(() => _emailHistory = current);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _emailCtrl.text.trim();
    await _saveEmailToHistory(email);
    await ref.read(authControllerProvider.notifier).login(
          email: email,
          password: _passCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (_, next) {
      if (next.status == AuthStatus.authenticated) {
        context.go('/home');
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Selamat datang kembali',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const LeafMotif(size: 24),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masuk ke akunmu',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 14),
                    ),
                    const SizedBox(height: 28),
                    if (authState.error != null) ...[
                      AuthErrorBanner(message: authState.error!),
                      const SizedBox(height: 16),
                    ],
                    LayoutBuilder(
                      builder: (context, constraints) => RawAutocomplete<String>(
                        textEditingController: _emailCtrl,
                        focusNode: _emailFocusNode,
                        optionsBuilder: (TextEditingValue val) {
                          if (_emailHistory.isEmpty) {
                            return const Iterable<String>.empty();
                          }
                          final q = val.text.trim().toLowerCase();
                          if (q.isEmpty) return _emailHistory;
                          return _emailHistory.where(
                            (e) => e.toLowerCase().contains(q),
                          );
                        },
                        onSelected: (selection) {
                          _emailCtrl.text = selection;
                          _emailCtrl.selection = TextSelection.collapsed(offset: selection.length);
                        },
                        fieldViewBuilder: (ctx, ctrl, focusNode, onFieldSubmitted) {
                          return AppTextField(
                            controller: ctrl,
                            focusNode: focusNode,
                            isFilled: true,
                            hintText: 'Email',
                            prefixIcon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Email tidak boleh kosong';
                              }
                              if (!v.contains('@')) return 'Email tidak valid';
                              return null;
                            },
                          );
                        },
                        optionsViewBuilder: (ctx, onSelected, options) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(14),
                              color: AppColors.surface,
                              child: Container(
                                width: constraints.maxWidth,
                                constraints: const BoxConstraints(maxHeight: 210),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: ListView.separated(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  shrinkWrap: true,
                                  itemCount: options.length,
                                  separatorBuilder: (_, __) => const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                  itemBuilder: (_, idx) {
                                    final option = options.elementAt(idx);
                                    return ListTile(
                                      dense: true,
                                      leading: const Icon(
                                        Icons.history,
                                        size: 18,
                                        color: AppColors.muted,
                                      ),
                                      title: Text(
                                        option,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: AppColors.muted,
                                        ),
                                        tooltip: 'Hapus dari riwayat',
                                        onPressed: () => _removeEmailFromHistory(option),
                                      ),
                                      onTap: () => onSelected(option),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _passCtrl,
                      isFilled: true,
                      isPassword: true,
                      hintText: 'Kata sandi',
                      prefixIcon: Icons.lock_outline,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submit(),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Password tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Hubungi admin untuk reset kata sandi.')),
                          );
                        },
                        child: const Text(
                          'Lupa kata sandi?',
                          style: TextStyle(
                            color: AppColors.brown,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.brown,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AccentButton(
                      label: 'Masuk',
                      isPill: true,
                      isLoading: authState.isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Belum punya akun?', style: TextStyle(color: AppColors.muted)),
                        TextButton(
                          onPressed: () => context.go('/register'),
                          child: const Text(
                            'Daftar',
                            style: TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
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
