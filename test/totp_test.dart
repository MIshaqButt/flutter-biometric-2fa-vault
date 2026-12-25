import 'package:flutter_biometric_2fa_vault/flutter_biometric_2fa_vault.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matches official RFC 6238 SHA-1 test vector (t=59, 8 digits)', () {
    // ASCII "12345678901234567890" encoded in Base32
    const secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
    final code = generateTotp(
      base32Secret: secret,
      unixSeconds: 59,
      digits: 8,
    );
    expect(code, '94287082');
    expect(totpSecondsRemaining(59), 1);
    expect(totpSecondsRemaining(60), 30);
  });

  test('parses and round-trips otpauth://totp URI', () {
    const uri =
        'otpauth://totp/GitHub:MIshaqButt?secret=JBSWY3DPEHPK3PXP&issuer=GitHub&digits=6&period=30';
    final entry = VaultEntry.fromOtpAuthUri(uri, id: 'gh-1');
    expect(entry.issuer, 'GitHub');
    expect(entry.accountName, 'MIshaqButt');
    expect(entry.secretBase32, 'JBSWY3DPEHPK3PXP');
    expect(entry.toOtpAuthUri(), contains('issuer=GitHub'));
  });

  test('rejects invalid Base32 secrets', () {
    expect(() => decodeBase32('INVALID!@#'), throwsFormatException);
  });
}
