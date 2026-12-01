part of 'pages.dart';

class LoginPage extends StatelessWidget {
  final FixItUiFactory uiFactory;
  final VoidCallback onToggleTheme;

  const LoginPage({
    super.key,
    required this.uiFactory,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => LoginViewModel(
        authRepository: ctx.read<AuthRepository>(),
      ),
      child: _LoginPageView(
        uiFactory: uiFactory,
        onToggleTheme: onToggleTheme,
      ),
    );
  }
}

class _LoginPageView extends StatefulWidget {
  final FixItUiFactory uiFactory;
  final VoidCallback onToggleTheme;

  const _LoginPageView({
    required this.uiFactory,
    required this.onToggleTheme,
  });

  @override
  State<_LoginPageView> createState() => _LoginPageViewState();
}

class _LoginPageViewState extends State<_LoginPageView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  StreamSubscription<LoginEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final viewModel = context.read<LoginViewModel>();
      _effectSubscription = viewModel.effects.listen((effect) {
        if (!mounted) {
          return;
        }
        if (effect is ShowLoginErrorEffect) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(effect.message)),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemoAccount(LoginViewModel viewModel, UserAccount demo) {
    final selected = viewModel.applyDemoAccount(demo);
    _emailController.text = selected.email;
    _passwordController.text = 'fixit2026';
  }

  Future<void> _submitLogin(LoginViewModel viewModel) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Konfirmasi Masuk FixIT',
      details: [
        'Email: $email',
        'Peran: ${viewModel.selectedRole.displayName}',
      ],
      confirmLabel: 'Masuk',
    );

    if (confirmed && mounted) {
      await viewModel.login(
        email,
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginViewModel>(
      builder: (context, viewModel, child) {
        final loginState = viewModel.state;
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
                      selected: viewModel.selectedRole == role,
                      onSelected: (selected) {
                        if (selected) {
                          viewModel.selectRole(role);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                if (loginState is LoginError) ...[
                  widget.uiFactory.createAlertBanner(
                    title: 'Gagal Masuk',
                    message: loginState.message,
                    icon: Icons.error_outline,
                    isUrgent: true,
                    onTap: viewModel.retryLogin,
                  ),
                  const SizedBox(height: 12),
                ],
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (_) => viewModel.onInputChanged(),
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
                        obscureText: viewModel.obscurePassword,
                        onChanged: (_) => viewModel.onInputChanged(),
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi',
                          hintText: 'Minimal 6 karakter',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            onPressed: viewModel.togglePasswordVisibility,
                            icon: Icon(
                              viewModel.obscurePassword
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
                          onPressed: viewModel.isLoading
                              ? null
                              : () => _submitLogin(viewModel),
                          icon: viewModel.isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.login),
                          label: Text(
                            viewModel.isLoading
                                ? 'Memproses...'
                                : 'Masuk ke FixIT',
                          ),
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
                        ...viewModel.demoAccounts.map((demo) {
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
                            onTap: () => _fillDemoAccount(viewModel, demo),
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
