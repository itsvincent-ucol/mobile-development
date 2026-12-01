import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../patterns/abstract_factory/fixit_ui_factory.dart';
import '../viewmodels/login_viewmodel.dart';

class LoginPage extends StatefulWidget {
  final FixItUiFactory uiFactory;
  final VoidCallback onToggleTheme;

  const LoginPage({
    super.key,
    required this.uiFactory,
    required this.onToggleTheme,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _viewModel = LoginViewModel();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _viewModel.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemoAccount(UserAccount demo) {
    final selected = _viewModel.applyDemoAccount(demo);
    _emailController.text = selected.email;
    _passwordController.text = 'fixit2026';
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Masuk FixIT'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email: $email'),
              const SizedBox(height: 6),
              Text('Peran: ${_viewModel.selectedRole.displayName}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Masuk'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      _viewModel.login(email);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Masuk FixIT'),
            actions: [
              IconButton(
                tooltip: 'Ganti Tema (${widget.uiFactory.modeName})',
                onPressed: widget.onToggleTheme,
                icon: Icon(
                  widget.uiFactory.isDark ? Icons.light_mode : Icons.dark_mode,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.build_circle_outlined,
                          size: 38,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'FixIT Support Sekolah',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Silakan masuk sebagai User (Guru/Staf) atau Admin (Teknisi ICT)',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Pilih Peran Login',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: UserRole.values.map((role) {
                    return ChoiceChip(
                      avatar: Icon(
                        role == UserRole.user
                            ? Icons.school
                            : Icons.engineering,
                        size: 18,
                      ),
                      label: Text(role.displayName),
                      selected: _viewModel.selectedRole == role,
                      onSelected: (selected) {
                        if (selected) {
                          _viewModel.selectRole(role);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Sekolah (.sch.id)',
                          hintText: 'divi.guru@sekolah.sch.id',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email sekolah wajib diisi';
                          }
                          if (!value.contains('@')) {
                            return 'Format email harus mengandung @';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _viewModel.obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi',
                          hintText: 'Minimal 6 karakter',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            onPressed: _viewModel.togglePasswordVisibility,
                            icon: Icon(
                              _viewModel.obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 6) {
                            return 'Kata sandi minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submitLogin,
                          icon: const Icon(Icons.login),
                          label: const Text('Masuk ke FixIT'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Akun Contoh (Klik untuk isi cepat)',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        ..._viewModel.demoAccounts.map((demo) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              child: Icon(
                                demo.role == UserRole.user
                                    ? Icons.school
                                    : Icons.engineering,
                                size: 18,
                              ),
                            ),
                            title: Text(
                              '${demo.name} — ${demo.role.displayName}',
                            ),
                            subtitle: Text(demo.email),
                            trailing:
                                const Icon(Icons.arrow_forward_ios, size: 14),
                            onTap: () => _fillDemoAccount(demo),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
