import 'package:fixit/model/ticket_enums.dart';
import 'package:fixit/model/user_account.dart';
import 'package:fixit/patterns/creational/singleton/session_manager.dart';
import 'package:fixit/viewmodel/account_viewmodel.dart';
import 'package:fixit/viewmodel/app_viewmodel.dart';
import 'package:fixit/viewmodel/home_viewmodel.dart';
import 'package:fixit/viewmodel/login_viewmodel.dart';
import 'package:fixit/viewmodel/report_ticket_viewmodel.dart';
import 'package:fixit/viewmodel/ticket_detail_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    FixItSessionManager().resetToDefaults();
  });

  test('AppViewModel reacts to LoginViewModel and AccountViewModel events',
      () async {
    final appVm = AppViewModel();
    final loginVm = LoginViewModel();
    final accountVm = AccountViewModel();

    expect(appVm.isLoggedIn, isFalse);

    loginVm.selectRole(UserRole.admin);
    await loginVm.login('luwis.ict@sekolah.sch.id');
    await Future<void>.delayed(Duration.zero);

    expect(appVm.isLoggedIn, isTrue);
    expect(accountVm.activeAccount.role, UserRole.admin);

    accountVm.logout();
    await Future<void>.delayed(Duration.zero);

    expect(appVm.isLoggedIn, isFalse);

    appVm.dispose();
    loginVm.dispose();
    accountVm.dispose();
  });

  test('HomeViewModel updates counts reactively when ReportTicketViewModel commits',
      () async {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
    final homeVm = HomeViewModel();
    final reportVm = ReportTicketViewModel();
    await Future<void>.delayed(Duration.zero);

    final initialCount = homeVm.allTickets.length;
    reportVm.selectUrgency(TicketUrgency.high);
    reportVm.addPhoto(PhotoSource.camera);

    final draft = reportVm.buildDraftTicket(
      title: 'Proyektor mati mendadak',
      location: 'Ruang 11-A',
      description: 'Tidak ada tampilan sama sekali.',
      reporterPhone: '081234567801',
    );
    reportVm.commitTicket(draft);
    await Future<void>.delayed(Duration.zero);

    expect(homeVm.allTickets.length, initialCount + 1);
    expect(homeVm.openCount, 2);

    homeVm.dispose();
    reportVm.dispose();
  });

  test('TicketDetailViewModel enforces Admin role and updates ticket status',
      () async {
    FixItSessionManager().resetToDefaults(startLoggedIn: true);
    final userDetailVm = TicketDetailViewModel(ticketId: 'FIX-101');
    expect(userDetailVm.canManageTicket, isFalse);
    userDetailVm.dispose();

    final loginVm = LoginViewModel();
    loginVm.selectRole(UserRole.admin);
    await loginVm.login('luwis.ict@sekolah.sch.id');

    final adminDetailVm = TicketDetailViewModel(ticketId: 'FIX-101');
    expect(adminDetailVm.canManageTicket, isTrue);

    adminDetailVm.takeWorkOrder();
    expect(adminDetailVm.ticket?.status, TicketStatus.inProgress);

    adminDetailVm.attachProofPhoto(PhotoSource.camera);
    adminDetailVm.resolveTicket('Kabel HDMI diganti baru.');
    expect(adminDetailVm.ticket?.status, TicketStatus.resolved);

    loginVm.dispose();
    adminDetailVm.dispose();
  });
}
