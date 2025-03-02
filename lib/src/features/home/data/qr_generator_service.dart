import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';

class QRGeneratorService {
  static QrImageView generateQRCode(String uid, double size) {
    return QrImageView(
      data: uid,
      version: QrVersions.auto,
      size: size,
      backgroundColor: Colors.white,
    );
  }
}
