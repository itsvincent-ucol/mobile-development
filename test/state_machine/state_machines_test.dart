import 'package:fixit/model/photo_attachment.dart';
import 'package:fixit/model/ticket_enums.dart';
import 'package:fixit/model/user_account.dart';
import 'package:fixit/state_machine/login_state_machine.dart';
import 'package:fixit/state_machine/photo_upload_state_machine.dart';
import 'package:fixit/state_machine/ticket_fetch_state_machine.dart';
import 'package:fixit/state_machine/ticket_lifecycle_state_machine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginStateMachine', () {
    test('Given Idle + When valid Submit -> Then Loading -> Success', () {
      const s1 = LoginIdle();
      final s2 = LoginStateMachine.reduce(
        s1,
        const LoginSubmitted(
          email: 'divi.guru@sekolah.sch.id',
          password: 'password123',
        ),
      );
      expect(s2, isA<LoginLoading>());

      const account = UserAccount(
        id: 'u1',
        name: 'Pak Divi',
        email: 'divi.guru@sekolah.sch.id',
        phone: '081234567801',
        department: 'Ruang 10-A',
        role: UserRole.user,
      );
      final s3 = LoginStateMachine.reduce(s2, const LoginResponseOk(account));
      expect(s3, isA<LoginSuccess>());
    });

    test('Given Loading + When Submit again -> Then ignored (anti double-tap)',
        () {
      const s1 = LoginLoading();
      final s2 = LoginStateMachine.reduce(
        s1,
        const LoginSubmitted(
          email: 'divi.guru@sekolah.sch.id',
          password: 'password123',
        ),
      );
      expect(identical(s1, s2), isTrue);
    });

    test('Given Error + When Retry -> Then Loading', () {
      const s1 = LoginError('Timeout');
      final s2 = LoginStateMachine.reduce(s1, const LoginRetryRequested());
      expect(s2, isA<LoginLoading>());
    });
  });

  group('TicketFetchStateMachine', () {
    test('Given Idle -> Loading -> Empty or Error -> Retry -> Loading', () {
      final s1 = TicketFetchStateMachine.reduce(
        const TicketFetchIdle(),
        const FetchTicketsRequested(),
      );
      expect(s1, isA<TicketFetchLoading>());

      final sEmpty = TicketFetchStateMachine.reduce(
        s1,
        const FetchTicketsSucceeded([]),
      );
      expect(sEmpty, isA<TicketFetchEmpty>());

      final sError = TicketFetchStateMachine.reduce(
        const TicketFetchLoading(),
        const FetchTicketsFailed('No internet'),
      );
      expect(sError, isA<TicketFetchError>());

      final sRetry = TicketFetchStateMachine.reduce(
        sError,
        const RetryFetchRequested(),
      );
      expect(sRetry, isA<TicketFetchLoading>());
    });
  });

  group('PhotoUploadStateMachine', () {
    test('Given Idle -> Selecting -> Uploading -> Cancelled / Completed', () {
      final s1 = PhotoUploadStateMachine.reduce(
        const PhotoUploadIdle(),
        const PickPhotoRequested(currentCount: 0, maxCount: 3),
      );
      expect(s1, isA<PhotoUploadSelecting>());

      final s2 = PhotoUploadStateMachine.reduce(
        s1,
        const PhotoSelected(PhotoSource.camera),
      );
      expect(s2, isA<PhotoUploading>());

      final sCancelled = PhotoUploadStateMachine.reduce(
        s2,
        const CancelUploadRequested(),
      );
      expect(sCancelled, isA<PhotoUploadCancelled>());

      final maxBlocked = PhotoUploadStateMachine.reduce(
        const PhotoUploadIdle(),
        const PickPhotoRequested(currentCount: 3, maxCount: 3),
      );
      expect(maxBlocked, isA<PhotoUploadIdle>());
    });
  });

  group('TicketLifecycleStateMachine', () {
    test('Enforces Admin role and proof photo guard before Resolved', () {
      final deniedUser = TicketLifecycleStateMachine.reduce(
        TicketStatus.open,
        const TakeWorkOrderEvent(UserRole.user),
      );
      expect(deniedUser, TicketStatus.open);

      final inProgress = TicketLifecycleStateMachine.reduce(
        TicketStatus.open,
        const TakeWorkOrderEvent(UserRole.admin),
      );
      expect(inProgress, TicketStatus.inProgress);

      final missingProof = TicketLifecycleStateMachine.reduce(
        inProgress,
        const ResolveTicketEvent(
          actorRole: UserRole.admin,
          proofPhoto: null,
          diagnosisNote: 'Selesai',
        ),
      );
      expect(missingProof, TicketStatus.inProgress);

      final resolved = TicketLifecycleStateMachine.reduce(
        inProgress,
        ResolveTicketEvent(
          actorRole: UserRole.admin,
          proofPhoto: PhotoAttachment(
            id: 'p1',
            fileName: 'proof.jpg',
            source: PhotoSource.camera,
            capturedAt: DateTime.now(),
          ),
          diagnosisNote: 'Kabel diganti',
        ),
      );
      expect(resolved, TicketStatus.resolved);
    });
  });
}
