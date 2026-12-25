import 'dart:typed_data';

/// Decodes an RFC 3548 Base32 secret (ignoring spaces, dashes, and padding).
Uint8List decodeBase32(String input) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  final cleaned = input.toUpperCase().replaceAll(RegExp(r'[\s=-]'), '');
  if (cleaned.isEmpty) {
    throw const FormatException('Base32 secret must not be empty.');
  }

  final output = <int>[];
  var buffer = 0;
  var bitsLeft = 0;

  for (final codeUnit in cleaned.codeUnits) {
    final char = String.fromCharCode(codeUnit);
    final value = alphabet.indexOf(char);
    if (value == -1) {
      throw FormatException('Invalid Base32 character: "$char"');
    }
    buffer = (buffer << 5) | value;
    bitsLeft += 5;
    if (bitsLeft >= 8) {
      bitsLeft -= 8;
      output.add((buffer >> bitsLeft) & 0xff);
    }
  }
  return Uint8List.fromList(output);
}

int _rotl32(int x, int n) => ((x << n) | (x >>> (32 - n))) & 0xffffffff;

/// Pure-Dart SHA-1 (RFC 3174) for zero-dependency offline HMAC-SHA1/TOTP.
Uint8List sha1Bytes(Uint8List message) {
  var h0 = 0x67452301;
  var h1 = 0xEFCDAB89;
  var h2 = 0x98BADCFE;
  var h3 = 0x10325476;
  var h4 = 0xC3D2E1F0;

  final bitLen = message.length * 8;
  final paddedLen = ((message.length + 9 + 63) ~/ 64) * 64;
  final padded = Uint8List(paddedLen)..setRange(0, message.length, message);
  padded[message.length] = 0x80;

  final bd = ByteData.sublistView(padded);
  bd.setUint64(paddedLen - 8, bitLen, Endian.big);

  final w = List<int>.filled(80, 0);
  for (var offset = 0; offset < paddedLen; offset += 64) {
    for (var i = 0; i < 16; i++) {
      w[i] = bd.getUint32(offset + i * 4, Endian.big);
    }
    for (var i = 16; i < 80; i++) {
      w[i] = _rotl32(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
    }

    var a = h0;
    var b = h1;
    var c = h2;
    var d = h3;
    var e = h4;

    for (var i = 0; i < 80; i++) {
      int f;
      int k;
      if (i < 20) {
        f = (b & c) | ((~b & 0xffffffff) & d);
        k = 0x5A827999;
      } else if (i < 40) {
        f = b ^ c ^ d;
        k = 0x6ED9EBA1;
      } else if (i < 60) {
        f = (b & c) | (b & d) | (c & d);
        k = 0x8F1BBCDC;
      } else {
        f = b ^ c ^ d;
        k = 0xCA62C1D6;
      }

      final temp = (_rotl32(a, 5) + f + e + k + w[i]) & 0xffffffff;
      e = d;
      d = c;
      c = _rotl32(b, 30);
      b = a;
      a = temp;
    }

    h0 = (h0 + a) & 0xffffffff;
    h1 = (h1 + b) & 0xffffffff;
    h2 = (h2 + c) & 0xffffffff;
    h3 = (h3 + d) & 0xffffffff;
    h4 = (h4 + e) & 0xffffffff;
  }

  final out = ByteData(20)
    ..setUint32(0, h0, Endian.big)
    ..setUint32(4, h1, Endian.big)
    ..setUint32(8, h2, Endian.big)
    ..setUint32(12, h3, Endian.big)
    ..setUint32(16, h4, Endian.big);
  return out.buffer.asUint8List();
}

/// Computes HMAC-SHA1 (RFC 2104) for the given key and message.
Uint8List hmacSha1(Uint8List key, Uint8List message) {
  const blockSize = 64;
  var normalizedKey = key.length > blockSize ? sha1Bytes(key) : key;
  final paddedKey = Uint8List(blockSize)
    ..setRange(0, normalizedKey.length, normalizedKey);

  final oKeyPad = Uint8List(blockSize);
  final iKeyPad = Uint8List(blockSize);
  for (var i = 0; i < blockSize; i++) {
    oKeyPad[i] = paddedKey[i] ^ 0x5c;
    iKeyPad[i] = paddedKey[i] ^ 0x36;
  }

  final inner = Uint8List(blockSize + message.length)
    ..setRange(0, blockSize, iKeyPad)
    ..setRange(blockSize, blockSize + message.length, message);
  final innerHash = sha1Bytes(inner);

  final outer = Uint8List(blockSize + innerHash.length)
    ..setRange(0, blockSize, oKeyPad)
    ..setRange(blockSize, blockSize + innerHash.length, innerHash);
  return sha1Bytes(outer);
}

/// Generates an RFC 6238 TOTP code using HMAC-SHA1.
String generateTotp({
  required String base32Secret,
  required int unixSeconds,
  int period = 30,
  int digits = 6,
}) {
  final key = decodeBase32(base32Secret);
  final counter = unixSeconds ~/ period;
  final counterBytes = Uint8List(8);
  ByteData.sublistView(counterBytes).setUint64(0, counter, Endian.big);

  final digest = hmacSha1(key, counterBytes);
  final offset = digest[digest.length - 1] & 0x0f;
  final binary = ((digest[offset] & 0x7f) << 24) |
      ((digest[offset + 1] & 0xff) << 16) |
      ((digest[offset + 2] & 0xff) << 8) |
      (digest[offset + 3] & 0xff);

  var modulo = 1;
  for (var i = 0; i < digits; i++) {
    modulo *= 10;
  }
  return (binary % modulo).toString().padLeft(digits, '0');
}

/// Seconds remaining until the current TOTP time step rotates.
int totpSecondsRemaining(int unixSeconds, {int period = 30}) {
  return period - (unixSeconds % period);
}
