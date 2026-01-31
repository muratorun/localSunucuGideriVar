import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploader
    extends
        StatefulWidget {
  const ImageUploader({
    super.key,
    required this.onImageSelected,
  });

  final ValueChanged<
    File?
  >
  onImageSelected;

  @override
  State<
    ImageUploader
  >
  createState() => _ImageUploaderState();
}

class _ImageUploaderState
    extends
        State<
          ImageUploader
        > {
  File? _selected;

  Future<
    void
  >
  _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (image ==
        null) {
      return;
    }
    final file = File(
      image.path,
    );
    setState(
      () {
        _selected = file;
      },
    );
    widget.onImageSelected(
      file,
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selected !=
            null)
          ClipRRect(
            borderRadius: BorderRadius.circular(
              12,
            ),
            child: Image.file(
              _selected!,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          )
        else
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(
                12,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.add_a_photo,
                size: 40,
              ),
            ),
          ),
        const SizedBox(
          height: 8,
        ),
        OutlinedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(
            Icons.upload,
          ),
          label: const Text(
            'Görsel Seç',
          ),
        ),
      ],
    );
  }
}
