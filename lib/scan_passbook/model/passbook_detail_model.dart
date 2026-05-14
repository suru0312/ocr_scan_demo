class PassbookDetails {
  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;
  final bool isValid;
  final String? error;

  const PassbookDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    required this.isValid,
    this.error,
  });
}