import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:ocr_scan_demo/scan_card/view/card_preview.dart';

import '../view/card_details.dart';
import '../view/card_parser.dart';
import '../view/ocr_service.dart';

class ScanCardController extends GetxController{
  CameraController? cameraController;
  bool isInitialized = false;
  bool isScanning = false;
  CardDetails? cardDetails;

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();

    final backCamera = cameras.firstWhere(
          (camera) =>
      camera.lensDirection ==
          CameraLensDirection.back,
    );

    cameraController = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,

    );

    await cameraController!.initialize();
    isInitialized = true;
    update();

  }

  Future<void> scanCard() async {
    if (cameraController == null || isScanning) {
      return;
    }


      isScanning = true;
    update();

    try {
      final picture =
      await cameraController!.takePicture();

      final rawText = await OCRService.extractText(
        File(picture.path),
      );
      debugPrint('raw text.. $rawText ......');
      final details = CardParser.parseCard(rawText);
      cardDetails = details;
      Get.to(CardPreview(cardDetails: cardDetails));

    } catch (e) {
      debugPrint('Scan error: $e');
    } finally {
      isScanning = false;
      update();

    }
  }
}