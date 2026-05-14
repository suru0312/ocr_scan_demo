import 'package:flutter/material.dart';

import '../model/passbook_detail_model.dart';


class PassbookPreview extends StatelessWidget {
  final PassbookDetails passbookDetails;

  const PassbookPreview({
    super.key,
    required this.passbookDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Passbook Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Center(
            child: Padding(
              padding:
              const EdgeInsets.all(16),
              child: passbookDetails.isValid
                  ? Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,
                children: [
                  Text(
                    'Account Holder Name:',
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  Text(
                    passbookDetails
                        .accountHolderName ??
                        '-',
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Text(
                    'Account Number:',
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  Text(
                    passbookDetails
                        .accountNumber ??
                        '-',
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Text(
                    'IFSC Code:',
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  Text(
                    passbookDetails
                        .ifscCode ??
                        '-',
                  ),
                ],
              )
                  : Center(
                child: Text(
                  passbookDetails.error ??
                      'No details found',
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}