part of 'pages.dart';

class FixItApp extends StatelessWidget {
  const FixItApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthRepository authRepository = FixItAuthRepository();
    final TicketRepository ticketRepository =
        CachingTicketRepositoryDecorator(FixItTicketRepository());
    final TemplateRepository templateRepository = FixItTemplateRepository();
    final NotificationRepository notificationRepository =
        FixItNotificationRepository();
    final AiDiagnosisRepository aiDiagnosisRepository =
        FixItAiDiagnosisRepository();
    final AssetRepository assetRepository = FixItAssetRepository();

    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<TicketRepository>.value(value: ticketRepository),
        Provider<TemplateRepository>.value(value: templateRepository),
        Provider<NotificationRepository>.value(value: notificationRepository),
        Provider<AiDiagnosisRepository>.value(value: aiDiagnosisRepository),
        Provider<AssetRepository>.value(value: assetRepository),
        ChangeNotifierProvider(
          create: (_) => AppViewModel(authRepository: authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(
            ticketRepository: ticketRepository,
            authRepository: authRepository,
            notificationRepository: notificationRepository,
            aiDiagnosisRepository: aiDiagnosisRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationsViewModel(
            notificationRepository: notificationRepository,
            authRepository: authRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TemplateCatalogViewModel(
            repository: templateRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AccountViewModel(
            authRepository: authRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AssetHierarchyViewModel(
            assetRepository: assetRepository,
            ticketRepository: ticketRepository,
            authRepository: authRepository,
          ),
        ),
      ],
      child: Consumer<AppViewModel>(
        builder: (context, appViewModel, child) {
          return MaterialApp(
            title: 'FixIT Support',
            debugShowCheckedModeBanner: false,
            theme: appViewModel.uiFactory.buildTheme(),
            home: appViewModel.isLoggedIn
                ? HomePage(
                    uiFactory: appViewModel.uiFactory,
                    onToggleTheme: appViewModel.toggleTheme,
                  )
                : LoginPage(
                    uiFactory: appViewModel.uiFactory,
                    onToggleTheme: appViewModel.toggleTheme,
                  ),
          );
        },
      ),
    );
  }
}
