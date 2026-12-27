import 'dart:convert';

import 'package:carpets_tasks/core/constants/app_prefs.dart';
import 'package:carpets_tasks/core/utils/prefs_service.dart';
import 'package:carpets_tasks/features/auth/data/auth_local_service.dart';
import 'package:carpets_tasks/features/auth/data/local_password_verifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  test('first-run setup and login verification', () async {
    final auth = const AuthLocalService();
    expect(auth.hasPassword, isFalse);

    expect(await auth.setupPassword('correct horse'), isTrue);
    expect(auth.hasPassword, isTrue);
    expect(auth.verifyPassword('correct horse'), isTrue);
    expect(auth.verifyPassword('wrong'), isFalse);
  });

  test('change password requires correct old password', () async {
    final auth = const AuthLocalService();
    await auth.setupPassword('old password');
    final before = PrefsService.appPassword;
    final beforeSalt = (jsonDecode(before!) as Map<String, dynamic>)['salt'];

    expect(
      await auth.changePassword(
        oldPassword: 'wrong',
        newPassword: 'new password',
      ),
      isFalse,
    );
    expect(PrefsService.appPassword, before);

    expect(
      await auth.changePassword(
        oldPassword: 'old password',
        newPassword: 'new password',
      ),
      isTrue,
    );
    final after = PrefsService.appPassword!;
    final afterSalt = (jsonDecode(after) as Map<String, dynamic>)['salt'];
    expect(after, isNot(before));
    expect(afterSalt, isNot(beforeSalt));
    expect(auth.verifyPassword('old password'), isFalse);
    expect(auth.verifyPassword('new password'), isTrue);
  });

  test(
    'legacy plaintext password is rejected and replaced by a verifier',
    () async {
      await PrefsService.setAppPasswordVerifier('legacy plaintext');
      final auth = const AuthLocalService();

      expect(auth.hasPassword, isFalse);
      expect(auth.verifyPassword('legacy plaintext'), isFalse);

      expect(await auth.setupPassword('new secure password'), isTrue);
      expect(auth.verifyPassword('new secure password'), isTrue);
      expect(PrefsService.appPassword, isNot(contains('new secure password')));
    },
  );

  test('verifier is salted, versioned JSON without plaintext', () async {
    final auth = const AuthLocalService();
    await auth.setupPassword('secret-value');
    final record = PrefsService.appPassword!;

    expect(record, isNot(contains('secret-value')));
    final decoded = jsonDecode(record) as Map<String, dynamic>;
    expect(decoded['version'], LocalPasswordVerifier.version);
    expect(decoded['iterations'], LocalPasswordVerifier.iterations);
    expect(decoded['salt'], isA<String>());
    expect(decoded['verifier'], isA<String>());

    await auth.setupPassword('second password');
    expect(PrefsService.appPassword, record);
  });

  test('reset removes only app lock state', () async {
    final auth = const AuthLocalService();
    await auth.setupPassword('reset-me');
    await PrefsService.setString('unrelated_key', 'keep');

    await auth.resetPassword();

    expect(auth.hasPassword, isFalse);
    expect(PrefsService.getBool(AppPrefs.isFirstRun), isTrue);
    expect(PrefsService.getString('unrelated_key'), 'keep');
  });
}
