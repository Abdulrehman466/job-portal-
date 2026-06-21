import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Forgot your password?', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text("Enter your email and we'll send you a reset link.",
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _email,
                    label: 'Email',
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  const SizedBox(height: 20),
                  if (_sent)
                    const Text('✅ Reset link sent — check your inbox.', style: TextStyle(color: Colors.green)),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Send reset link',
                    isLoading: state.isLoading,
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      final ok =
                          await ref.read(authControllerProvider.notifier).sendPasswordReset(_email.text.trim());
                      if (ok) setState(() => _sent = true);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
