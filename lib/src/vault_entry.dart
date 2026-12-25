/// Represents a single 2FA TOTP entry inside the offline vault.
class VaultEntry {
  const VaultEntry({
    required this.id,
    required this.issuer,
    required this.accountName,
    required this.secretBase32,
    this.digits = 6,
    this.period = 30,
  });

  final String id;
  final String issuer;
  final String accountName;
  final String secretBase32;
  final int digits;
  final int period;

  /// Parses a standard `otpauth://totp/...` URI from a QR code.
  factory VaultEntry.fromOtpAuthUri(String rawUri, {required String id}) {
    final uri = Uri.parse(rawUri);
    if (uri.scheme != 'otpauth' || uri.host != 'totp') {
      throw const FormatException('Only otpauth://totp URIs are supported.');
    }
    final secret = uri.queryParameters['secret'];
    if (secret == null || secret.trim().isEmpty) {
      throw const FormatException('Missing required "secret" parameter.');
    }
    final label = Uri.decodeComponent(uri.path.replaceFirst('/', ''));
    final parts = label.split(':');
    final issuerFromLabel = parts.length > 1 ? parts.first.trim() : '';
    final accountName = parts.length > 1 ? parts.sublist(1).join(':').trim() : label.trim();
    final issuer = uri.queryParameters['issuer']?.trim() ?? issuerFromLabel;
    final digits = int.tryParse(uri.queryParameters['digits'] ?? '') ?? 6;
    final period = int.tryParse(uri.queryParameters['period'] ?? '') ?? 30;

    return VaultEntry(
      id: id,
      issuer: issuer.isEmpty ? 'Unknown' : issuer,
      accountName: accountName,
      secretBase32: secret.trim().toUpperCase(),
      digits: digits,
      period: period,
    );
  }

  /// Serializes this entry back into a standard `otpauth://totp/...` URI.
  String toOtpAuthUri() {
    final label = Uri.encodeComponent('$issuer:$accountName');
    return 'otpauth://totp/$label?secret=$secretBase32'
        '&issuer=${Uri.encodeQueryComponent(issuer)}'
        '&digits=$digits&period=$period';
  }
}
