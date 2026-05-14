import 'card_details.dart';

class CardParser {
  static CardDetails parseCard(String rawText) {
    final normalized = rawText.replaceAll('\n', ' ');

    final extractedNumber =
    _extractRawCardNumber(normalized);

    if (extractedNumber == null) {
      return const CardDetails(
        isValid: false,
        error: 'Unable to detect valid card number',
      );
    }

    return CardDetails(
      cardNumber: extractedNumber,
      expiryDate: _extractExpiry(normalized),
      cardHolderName: _extractName(rawText),
      isValid: true,
    );
  }

  static String? _extractRawCardNumber(String text) {
    // Regex to extract long OCR-recognized numeric strings
    // // containing digits (0-9) and possible misread characters (O, I, S, B),
    // // along with spaces and hyphens. Pattern is repeated 13 to 25 times.
    final regex = RegExp(r'((?:[0-9OISB\- ]+){13,25})');

    final matches = regex.allMatches(text);

    for (final match in matches) {
      String candidate = match.group(0)!;

      // OCR corrections
      candidate = candidate
          .replaceAll('O', '0')
          .replaceAll('I', '1')
          .replaceAll('S', '5')
          .replaceAll('B', '8');

      // remove spaces and hyphens
      candidate = candidate.replaceAll(
        RegExp(r'[\s-]'),
        '',
      );

      // keep only digits
      candidate = candidate.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );

      if (candidate.length < 13 ||
          candidate.length > 19) {
        continue;
      }

      // Must pass luhn
      if (_isValidLuhn(candidate)) {
        return candidate;
      }
    }

    return null;
  }

  static String? _extractExpiry(String text) {
    final normalized = text
        .replaceAll('\n', ' ')
    // replace multiple space ,tabs,single space
        .replaceAll(RegExp(r'\s+'), ' ')
        .toUpperCase();

    // Priority keywords usually found near expiry dates globally
    const keywords = [
      'VALID',
      'THRU',
      'VALID THRU',
      'GOOD THRU',
      'EXP',
      'EXPIRES',
      'EXPIRY',
      'EXPIRE',
    ];

    // Supported formats:
    // 12/32
    // 12-32
    // 12 32
    // 12/2032
    final expiryRegex = RegExp(
      r'(0[1-9]|1[0-2])\s*[/\-\s]\s*(\d{2}|\d{4})',
    );

    final candidates = <String>[];

    // STEP 1 → Find expiry near keywords (highest priority)
    for (final keyword in keywords) {
      final keywordRegex = RegExp(
        '$keyword.{0,20}?(0[1-9]|1[0-2])\\s*[/\\-\\s]\\s*(\\d{2}|\\d{4})',
        caseSensitive: false,
      );

      final match = keywordRegex.firstMatch(normalized);

      if (match != null) {
        final month = match.group(1);
        final year = match.group(2);

        if (month != null && year != null) {
          candidates.add('$month/$year');
        }
      }
    }

    // STEP 2 → Generic fallback scan
    final matches = expiryRegex.allMatches(normalized);

    for (final match in matches) {
      final month = match.group(1);
      final year = match.group(2);

      if (month == null || year == null) continue;

      candidates.add('$month/$year');
    }

    // STEP 3 → Validate and return best candidate
    for (final candidate in candidates) {
      final parts = candidate.split('/');

      if (parts.length != 2) continue;

      final mm = int.tryParse(parts[0]);
      var yy = int.tryParse(parts[1]);

      if (mm == null || yy == null) continue;

      // Convert YYYY → YY
      if (yy > 999) {
        yy = yy % 100;
      }

      // Basic validation
      if (mm < 1 || mm > 12) continue;

      // Accept realistic expiry years
      if (yy < 0 || yy > 99) continue;

      // Normalize output
      final normalizedYear =
      yy.toString().padLeft(2, '0');

      return '${parts[0]}/$normalizedYear';
    }

    return null;
  }

  static String? _extractName(String text) {
    final lines = text.split('\n');

    const blockedWords = [
      'VISA',
      'MASTERCARD',
      'RUPAY',
      'BANK',
      'CARD',
      'VALID',
      'THRU',
      'CVV',
      'EXP',
      'DEBIT',
      'CREDIT',
      'CUSTOMER',
      'CUSTOMERS',
      'TRAVEL',
      'TRAVELLING',
      'OVERSEAS',
      'PHONE',
      'BANKING',
      'PLATINUM',
      'CLASSIC',
      'GOLD',
      'WORLD',
      'SIGNATURE',
    ];

    for (final line in lines) {
      final cleaned = line
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ')
          .toUpperCase();

      if (cleaned.isEmpty) continue;

      // Reject numbers
      if (RegExp(r'\d').hasMatch(cleaned)) {
        continue;
      }

      // Reject symbols
      if (RegExp(r'[^A-Z\s]').hasMatch(cleaned)) {
        continue;
      }

      final words = cleaned.split(' ');

      // Person names usually have 2-3 words only
      if (words.length < 2 || words.length > 3) {
        continue;
      }

      // Reject very long lines
      if (cleaned.length > 25) {
        continue;
      }

      // Reject blocked banking words
      bool containsBlocked = blockedWords.any(
            (word) => cleaned.contains(word),
      );

      if (containsBlocked) {
        continue;
      }

      // Each word should look like a real name
      bool validWords = words.every(
            (word) => word.length >= 2 && word.length <= 12,
      );

      if (!validWords) {
        continue;
      }

      return cleaned;
    }

    return null;
  }

  static bool _isValidLuhn(String cardNumber) {
    int sum = 0;
    bool alternate = false;

    for (
    int i = cardNumber.length - 1;
    i >= 0;
    i--
    ) {
      int n = int.parse(cardNumber[i]);

      if (alternate) {
        n *= 2;

        if (n > 9) {
          n -= 9;
        }
      }

      sum += n;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }
}