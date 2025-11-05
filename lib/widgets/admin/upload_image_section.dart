import 'dart:io';
import 'package:flutter/material.dart';

/// Shared upload image section used by product and user forms.
///
/// - file: a local File to preview (preferred if provided)
/// - networkImageUrl: a network image URL to preview when file is null
/// - onPickImage: callback invoked when user taps the upload button
/// - displayAsWidget: when true, uses Image.file / Image.network widgets for preview
///   (useful for the user form where Image.file/Image.network behavior was original).
class UploadImageSection extends StatelessWidget {
  final File? file;
  final String? networkImageUrl;
  final VoidCallback? onPickImage;
  final bool displayAsWidget;

  const UploadImageSection({
    this.file,
    this.networkImageUrl,
    this.onPickImage,
    this.displayAsWidget = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 160,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
            image: displayAsWidget
                ? null
                : (file != null
                    ? DecorationImage(image: FileImage(file!), fit: BoxFit.cover)
                    : (networkImageUrl != null
                        ? DecorationImage(image: NetworkImage(networkImageUrl!), fit: BoxFit.cover)
                        : null)),
          ),
          clipBehavior: Clip.hardEdge,
          child: displayAsWidget
              ? (file != null
                  ? Image.file(file!, fit: BoxFit.cover, width: double.infinity)
                  : (networkImageUrl != null
                      ? Image.network(networkImageUrl!, fit: BoxFit.cover, width: double.infinity)
                      : const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 40,
                            color: Colors.grey,
                          ),
                        )))
              : (file == null && networkImageUrl == null
                  ? const Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 40,
                        color: Colors.grey,
                      ),
                    )
                  : null),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: onPickImage,
          child: Container(
            width: double.infinity,
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE7EAEF)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.upload_file, size: 18, color: Color(0xFF020C1F)),
                  SizedBox(width: 8),
                  Text(
                    'Unggah Gambar',
                    style: TextStyle(
                      color: Color(0xFF020C1F),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
