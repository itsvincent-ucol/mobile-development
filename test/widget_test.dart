import 'package:fixit/model/user_account.dart';
import 'package:fixit/patterns/creational/singleton/session_manager.dart';
import 'package:fixit/view/pages/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    FixItSessionManager().resetToDefaults();
  });

  testWidgets('LoginPage displays 2 roles, validates input, and logs in',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FixItApp());

    expect(find.text('FixIT Support Sekolah'), findsOneWidget);
    expect(find.text('User (Guru / Staf)'), findsOneWidget);
    expect(find.text('Admin (Teknisi ICT)'), findsOneWidget);

    final loginButton = find.text('Masuk ke FixIT');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Email sekolah wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);

    await tester.tap(find.text('Pak Divi — User (Guru / Staf)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Masuk FixIT'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('FixIT Support'), findsOneWidget);
    expect(find.text('Pak Divi • User (Guru / Staf)'), findsOneWidget);
  });

  testWidgets(
      'AccountPage logout returns to LoginPage and Admin hides User actions',
      (WidgetTester tester) async {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
    await tester.pumpWidget(const FixItApp());

    expect(find.text('AI Diagnosis'), findsOneWidget);
    expect(find.text('Buat Tiket'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.account_circle_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Profil & Sesi Akun'), findsOneWidget);

    final logoutButton = find.text('Logout & Ganti Akun');
    await tester.scrollUntilVisible(logoutButton, 200);
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('FixIT Support Sekolah'), findsOneWidget);

    final adminDemo = find.text('Pak Luwis — Admin (Teknisi ICT)');
    await tester.ensureVisible(adminDemo);
    await tester.tap(adminDemo);
    await tester.pumpAndSettle();

    final loginButton = find.text('Masuk ke FixIT');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(FixItSessionManager().activeAccount.role, UserRole.admin);
    expect(find.text('Pak Luwis • Admin (Teknisi ICT)'), findsOneWidget);
    expect(find.text('AI Diagnosis'), findsNothing);
    expect(find.text('Buat Tiket'), findsNothing);
  });

  testWidgets('Dashboard renders FixIT seed data and live queue bottom sheet',
      (WidgetTester tester) async {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
    await tester.pumpWidget(const FixItApp());
    await tester.pumpAndSettle();

    expect(find.text('FixIT Support'), findsOneWidget);
    expect(find.text('Antrean Live (3)'), findsOneWidget);

    await tester.tap(find.text('Antrean Live (3)'));
    await tester.pumpAndSettle();

    expect(find.text('Antrean Tiket Real-Time (3)'), findsOneWidget);
  });

  testWidgets('Theme toggle switches between Light and Dark Abstract Factory',
      (WidgetTester tester) async {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
    await tester.pumpWidget(const FixItApp());

    final darkModeButton = find.byIcon(Icons.dark_mode);
    expect(darkModeButton, findsOneWidget);

    await tester.tap(darkModeButton);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode), findsOneWidget);
  });

  testWidgets(
      'AI Smart Diagnosis supports camera photo analysis and escalates photo to ReportTicketPage',
      (WidgetTester tester) async {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
    await tester.pumpWidget(const FixItApp());

    await tester.tap(find.text('AI Diagnosis'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Foto & Analisis AI (Kamera)'));
    await tester.pumpAndSettle();

    expect(find.text('Ambil Foto Perangkat Bermasalah'), findsOneWidget);

    await tester.tap(find.text('Foto Layar Proyektor No Signal'));
    await tester.pumpAndSettle();

    expect(find.text('cam_proyektor_nosignal.jpg'), findsOneWidget);
    expect(find.text('Panduan Perbaikan Mandiri (3 Langkah)'), findsOneWidget);

    final escalateButton = find.text('Buat Tiket Laporan');
    await tester.ensureVisible(escalateButton);
    await tester.tap(escalateButton);
    await tester.pumpAndSettle();

    expect(find.text('Buat Tiket Laporan IT'), findsOneWidget);
    expect(find.text('Foto Kerusakan (1/3)'), findsOneWidget);
    expect(find.text('cam_proyektor_nosignal.jpg'), findsOneWidget);
  });

  testWidgets('Report Ticket validates required fields before submission',
      (WidgetTester tester) async {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
    await tester.pumpWidget(const FixItApp());

    await tester.tap(find.text('Buat Tiket'));
    await tester.pumpAndSettle();

    final submitButton = find.text('Kirim Tiket Laporan');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Judul masalah wajib diisi'), findsOneWidget);
    expect(find.text('Lokasi ruangan wajib diisi'), findsOneWidget);
    expect(find.text('Deskripsi kerusakan wajib diisi'), findsOneWidget);
  });
}
