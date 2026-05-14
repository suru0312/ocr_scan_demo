class CardDetails {
  final String? cardNumber;
  final String? expiryDate;
  final String? cardHolderName;

  final bool isValid;
  final String? error;

  const CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.cardHolderName,
    this.isValid = false,
    this.error,
  });

  String get maskedCardNumber {
    if (cardNumber == null || cardNumber!.length < 4) {
      return '';
    }

    final last4 = cardNumber!.substring(cardNumber!.length - 4);

    return 'XXXX XXXX XXXX $last4';
  }
}