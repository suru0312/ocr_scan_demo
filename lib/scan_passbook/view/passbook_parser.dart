import 'package:flutter/foundation.dart';
import '../model/passbook_detail_model.dart';

class PassbookParser {
  static PassbookDetails parse(String rawText) {
    final text = rawText.replaceAll('\r', '').replaceAll(RegExp(r'[ ]+'), ' ');

    final accountNumber = _extractAccountNumber(text);
    final accountHolderName = _extractName(text, accountNumber);
    final ifscCode = _extractIFSC(text);

    final isValid =
        accountNumber != null || accountHolderName != null || ifscCode != null;

    return PassbookDetails(
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      ifscCode: ifscCode,
      isValid: isValid,
      error: isValid ? null : 'No valid passbook details found',
    );
  }

  static String? _extractAccountNumber(String text) {
    final lines = text.split('\n');
    String? best;
    int bestScore = 0;

    for (final line in lines) {
      final lineUp = line.toUpperCase();
      print("lineup... ${lineUp}");
      final compact = line.replaceAll(' ', '');
      //A/C NO1234567890IFSC0012
      //1234567890
      // 0012
      for (final m in RegExp(r'\d+').allMatches(compact)) {
        print("number..... ${m}");
        final number = m.group(0)!;
        print("number... ${number}");
        final score = _scoreAccountNumber(number, lineUp);
        if (score > bestScore) {
          bestScore = score;
          best = number;
        }
      }
    }

    return best;
  }

  static int _scoreAccountNumber(String n, String lineUp) {
    final len = n.length;
    print('len... $len');
    print('line up... $lineUp');
    if (len < 9 || len > 18) {
      return 0;
    }

    int score = 5;

    if (len >= 11 && len <= 16) {
      score += 40;
    } else if (len == 9 || len == 10) {
      score += 5;
    } else {
      score += 15;
    }

    if (len == 10 && RegExp(r'^[6-9]').hasMatch(n)) {
      score -= 300;
    }
    if (len == 11 && RegExp(r'^0[6-9]').hasMatch(n)) {
      score -= 300;
    }
    if (len == 12 && RegExp(r'^91[6-9]').hasMatch(n)) {
      score -= 300;
    }
/// detect if data  is date
    if (len == 8 && _isDateLike(n)) {
      score -= 200;
    }

    if (RegExp(r'^(\d)\1+$').hasMatch(n)) {
      score -= 200;
    }
/// it strongly indicate tat is the ac no
    if (RegExp(
      r'(?:ACCOUNT|A\s*/\s*C|ACC)[\s.]*(?:NO|NUMBER|NUM|#)',
      caseSensitive: false,
    ).hasMatch(lineUp)) {
      score += 200;
    }
// if ther is string conatins a/c
    if (RegExp(r'A\s*/\s*C', caseSensitive: false).hasMatch(lineUp)) {
      score += 80;
    }
/// Savings/current account keywords
    if (RegExp(
      r'(?:SAVINGS|CURRENT|SB)\s*(?:A/?C|ACCOUNT)',
      caseSensitive: false,
    ).hasMatch(lineUp)) {
      score += 60;
    }
/// if it is mobile no.
    if (RegExp(
      r'\b(?:MOBILE|PHONE|CELL|TEL)\b',
      caseSensitive: false,
    ).hasMatch(lineUp)) {
      score -= 300;
    }
// if it is pincode
    if (RegExp(
      r'\b(?:PIN\s*CODE|PINCODE|PIN)\b',
      caseSensitive: false,
    ).hasMatch(lineUp)) {
      score -= 300;
    }
// if it is customer ID
    if (RegExp(
      r'\b(?:CUSTOMER\s*ID|CIF\s*NO?|CIF)\b',
      caseSensitive: false,
    ).hasMatch(lineUp)) {
      score -= 150;
    }
//    if it is ifsc code
    if (RegExp(
      r'\b(?:IFSC|MICR|SWIFT)\b',
      caseSensitive: false,
    ).hasMatch(lineUp)) {
      score -= 150;
    }
// if it is  nominee
    if (RegExp(
      r'\b(?:NOMINEE|NOMINATION)\b',
      caseSensitive: false,
    ).hasMatch(lineUp)) {
      score -= 100;
    }

    return score > 0 ? score : 0;
  }

  static bool _isDateLike(String n) {
    assert(n.length == 8);
    final dd = int.tryParse(n.substring(0, 2));
    final mm = int.tryParse(n.substring(2, 4));
    final yy = int.tryParse(n.substring(4));
    if (dd != null &&
        mm != null &&
        yy != null &&
        dd >= 1 &&
        dd <= 31 &&
        mm >= 1 &&
        mm <= 12 &&
        yy >= 1900 &&
        yy <= 2100) {
      return true;
    }
    final y2 = int.tryParse(n.substring(0, 4));
    final m2 = int.tryParse(n.substring(4, 6));
    final d2 = int.tryParse(n.substring(6));
    if (y2 != null &&
        m2 != null &&
        d2 != null &&
        y2 >= 1900 &&
        y2 <= 2100 &&
        m2 >= 1 &&
        m2 <= 12 &&
        d2 >= 1 &&
        d2 <= 31) {
      return true;
    }
    return false;
  }

  static String? _extractIFSC(String text) {
    final regex = RegExp(r'\b[A-Z]{4}0[A-Z0-9]{6}\b', caseSensitive: false);
    return regex.firstMatch(text)?.group(0)?.toUpperCase();
  }

  static String? _extractName(String text, String? accountNumber) {
    final lines = text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    debugPrint('[NameParser] Total lines: ${lines.length}');
    for (int i = 0; i < lines.length; i++) {
      debugPrint('[NameParser] [$i] "${lines[i]}"');
    }

    // Strategy 1: label + value on the same line
    final labelPattern = RegExp(
      r'(?:'
      r'(?:ACCOUNT|ACCT|A\s*/?\s*C|AC)\s*(?:HOLDER\s*)?NAME'
      r'|(?:ACCOUNT|ACCT|A\s*/?\s*C|AC)\s*HOLDER'
      r"|HOLDER'?S?\s*NAME"
      r'|CUSTOMER\s*NAME'
      r'|CUST\s*NAME'
      r'|MEMBER\s*NAME'
      r'|APPLICANT\s*NAME'
      r'|SUBSCRIBER\s*NAME'
      r'|DEPOSITOR'
      r'|NAME\s*OF\s*(?:ACCOUNT|ACCT)?\s*HOLDER'
      r'|^NAME\b'
      r')'
      r'[\s:.\-]+'
      r'([A-Za-z].{1,80})',
      caseSensitive: false,
    );

    for (final line in lines) {
      final m = labelPattern.firstMatch(line);
      if (m != null) {
        final candidate = _extractNameWords(m.group(1) ?? '');
        debugPrint('[NameParser] S1 hit  → line: "$line"');
        debugPrint('[NameParser] S1 raw  → "${m.group(1)}"  candidate: "$candidate"',
        );
        if (_isValidName(candidate)) {
          debugPrint('[NameParser] S1 OK   → "$candidate"');
          return candidate;
        }
        debugPrint(
          '[NameParser] S1 FAIL → "$candidate" did not pass validation',
        );
      }
    }

    // Strategy 2: label alone on one line, name on the next line
    const standaloneLabels = {
      'name',
      'ac name',
      'a/c name',
      'account name',
      'acct name',
      'account holder',
      'a/c holder',
      'ac holder',
      'acct holder',
      'account holder name',
      'a/c holder name',
      'ac holder name',
      'acct holder name',
      'holder name',
      "holder's name",
      'holders name',
      'customer name',
      'cust name',
      'member name',
      'depositor',
      'applicant name',
      'subscriber name',
      'name of holder',
      'name of account holder',
    };

    for (int i = 0; i < lines.length - 1; i++) {
      final norm = lines[i]
          .toLowerCase()
          .replaceAll(RegExp(r"[^a-z/'\s]"), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (standaloneLabels.contains(norm)) {
        final candidate = _extractNameWords(lines[i + 1]);
        debugPrint(
          '[NameParser] S2 hit  → label: "${lines[i]}"  next: "${lines[i + 1]}"',
        );
        debugPrint('[NameParser] S2 candidate: "$candidate"');
        if (_isValidName(candidate)) {
          debugPrint('[NameParser] S2 OK   → "$candidate"');
          return candidate;
        }
        debugPrint(
          '[NameParser] S2 FAIL → "$candidate" did not pass validation',
        );
      }
    }

    // Strategy 3: two-column layout — anchor on account number, scan next lines
    if (accountNumber != null) {
      for (int i = 0; i < lines.length; i++) {
        if (lines[i].replaceAll(' ', '').contains(accountNumber)) {
          debugPrint(
            '[NameParser] S3 account-number anchor at line $i: "${lines[i]}"',
          );
          for (int j = i + 1; j < lines.length && j <= i + 6; j++) {
            final candidate = _extractNameWords(lines[j]);
            debugPrint(
              '[NameParser] S3 probe [$j]: "${lines[j]}" → "$candidate"',
            );
            if (_isValidName(candidate)) {
              debugPrint('[NameParser] S3 OK → "$candidate"');
              return candidate;
            }
          }
          break;
        }
      }
    }

    debugPrint('[NameParser] No name found in any strategy');
    return null;
  }

  static String _extractNameWords(String raw) {
    final nameWords = <String>[];
    for (final word in raw.trim().split(RegExp(r'\s+'))) {
      if (nameWords.length >= 5) {
        break;
      }
      final clean = word.replaceAll(RegExp(r'[^A-Za-z]'), '');
      if (clean.isEmpty) {
        break;
      }
      if (_hasBankingWord([clean.toLowerCase()])) {
        break;
      }
      nameWords.add(clean.toUpperCase());
    }
    return nameWords.join(' ');
  }

  static bool _isValidName(String name) {
    if (name.isEmpty) {
      return false;
    }
    final words = name.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty || words.length > 5) {
      return false;
    }
    if (!words.every((w) => RegExp(r'^[A-Za-z]+$').hasMatch(w))) {
      return false;
    }
    if (!words.any((w) => w.length >= 3)) {
      return false;
    }
    if (words.where((w) => w.length == 1).length > 1) {
      return false;
    }
    if (words.length > 1 && words.any((w) => w.length == 2)) {
      return false;
    }
    return true;
  }

  static bool _hasBankingWord(List<String> words) {
    const blocklist = {
      'account',
      'acount',
      'acnt',
      'no',
      'number',
      'num',
      'customer',
      'id',
      'cif',
      'cust',
      'address',
      'city',
      'state',
      'country',
      'district',
      'taluka',
      'tehsil',
      'village',
      'road',
      'street',
      'nagar',
      'colony',
      'society',
      'mobile',
      'phone',
      'email',
      'contact',
      'tel',
      'res',
      'mob',
      'bank',
      'banking',
      'netbanking',
      'mobilebanking',
      'ltd',
      'limited',
      'pvt',
      'cooperative',
      'gramin',
      'nagari',
      'rural',
      'urban',
      'national',
      'india',
      'indian',
      'branch',
      'head',
      'office',
      'regional',
      'zonal',
      'circle',
      'ifsc',
      'micr',
      'swift',
      'iban',
      'pin',
      'code',
      'passbook',
      'savings',
      'current',
      'salary',
      'balance',
      'interest',
      'statement',
      'transaction',
      'transactions',
      'deposit',
      'withdrawal',
      'date',
      'opening',
      'closing',
      'scheme',
      'product',
      'type',
      'mode',
      'holder',
      'nominee',
      'nomination',
      'nominetion',
      'joint',
      'guardian',
      'app',
      'url',
      'download',
      'none',
      'register',
      'registered',
      'staff',
      'service',
      'facility',
      'limit',
      'minimum',
      'maximum',
    };
    return words.any((w) => blocklist.contains(w));
  }
}
