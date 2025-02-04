import 'package:flutter/material.dart';
import 'dart:io';

class ProfileImagePicker extends StatelessWidget {
  final File? imageFile;

  const ProfileImagePicker({
    super.key,
    this.imageFile,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 50,
      backgroundImage: imageFile != null
          ? FileImage(imageFile!)
          : const AssetImage('assets/images/profile/avatar_default.jpg'),
    );
  }
}
