import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../scan_card/view/card_scanner_page.dart';
import '../../scan_card/view/ocr_service.dart';
import '../../scan_passbook/model/passbook_detail_model.dart';
import '../../scan_passbook/view/passbook_parser.dart';
import '../../scan_passbook/view/passbook_preview.dart';
import '../../scan_passbook/view/passbook_scanner_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _processing = false;

  // ── Bottom sheet ──────────────────────────────────────────────

  void _showPassbookSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Scan Passbook',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Choose how you want to scan',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),

              // ── Camera option ──
              ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(ctx).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.camera_alt_rounded,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
                ),
                title: const Text('Camera'),
                subtitle: const Text('Open live camera to capture passbook'),
                onTap: () {
                  Navigator.pop(ctx);
                  Get.to(() => const PassbookScannerPage());
                },
              ),

              // ── Gallery option ──
              ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(ctx).colorScheme.secondaryContainer,
                  child: Icon(
                    Icons.photo_library_rounded,
                    color: Theme.of(ctx).colorScheme.secondary,
                  ),
                ),
                title: const Text('Gallery'),
                subtitle: const Text('Pick passbook image from gallery'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickFromGallery();
                },
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── Gallery flow ──────────────────────────────────────────────

  Future<void> _pickFromGallery() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null) return; // user cancelled

    setState(() => _processing = true);
    try {
      final file = File(picked.path);
      final rawText = await OCRService.extractTextPassbook(file);
      final PassbookDetails details = PassbookParser.parse(rawText);
      Get.to(() => PassbookPreview(passbookDetails: details));
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not process image. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  // ── UI ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => Get.to(() => const CardScannerPage()),
                    child: const Text('Scan Card'),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed:
                        _processing ? null : _showPassbookSourceSheet,
                    child: const Text('Scan Passbook'),
                  ),
                ],
              ),
            ),

            // Processing overlay while gallery image is being processed
            if (_processing)
              const ModalBarrier(
                color: Colors.black45,
                dismissible: false,
              ),
            if (_processing)
              const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Processing image…'),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
