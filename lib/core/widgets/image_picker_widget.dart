import 'dart:async';
import 'dart:typed_data';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';

class ImagePickerWidget extends StatefulWidget {
  final String label;
  final String? existingUrl;
  final void Function(Uint8List bytes, String extension) onImagePicked;
  final VoidCallback? onRemove;
  final double height;

  const ImagePickerWidget({
    super.key,
    required this.label,
    this.existingUrl,
    required this.onImagePicked,
    this.onRemove,
    this.height = 140,
  });

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  Uint8List? _pickedBytes;
  String? _pickedName;

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
      allowMultiple: true, // ← ده اللي كان ناقص
    );
    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      if (file.bytes != null) {
        final ext = file.extension ?? 'jpg';
        setState(() {
          _pickedBytes = file.bytes;
          _pickedName = file.name;
        });
        widget.onImagePicked(file.bytes!, ext);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _pickedBytes != null || widget.existingUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        InkWell(
          onTap: _pickImage,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            height: widget.height,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasImage
                    ? AppTheme.primary.withOpacity(0.5)
                    : AppTheme.cardBorder,
                style: BorderStyle.solid,
              ),
            ),
            child: hasImage ? _buildPreview() : _buildPlaceholder(),
          ),
        ),
        if (_pickedName != null) ...[
          SizedBox(height: 6.h),
          Text(
            _pickedName!,
            style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildPreview() {
    if (_pickedBytes != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              _pickedBytes!,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: _OverlayButton(icon: Icons.edit, onTap: _pickImage),
          ),
        ],
      );
    }
    // Existing URL
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            widget.existingUrl!,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: _OverlayButton(icon: Icons.edit, onTap: _pickImage),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.cloud_upload_outlined, color: AppTheme.textMuted, size: 28),
        SizedBox(height: 8.h),
        Text(
          'Click to upload image',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
        ),
        SizedBox(height: 4.h),
        Text(
          'PNG, JPG, WEBP',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
        ),
      ],
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _OverlayButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, color: Colors.white, size: 14),
      ),
    );
  }
}

// Multi-image picker
class MultiImagePickerWidget extends StatefulWidget {
  final String label;
  final List<String> existingUrls;
  final void Function(List<Uint8List> bytesList, List<String> extensions)
  onImagesPicked;

  const MultiImagePickerWidget({
    super.key,
    required this.label,
    required this.existingUrls,
    required this.onImagesPicked,
  });

  @override
  State<MultiImagePickerWidget> createState() => _MultiImagePickerWidgetState();
}

class _MultiImagePickerWidgetState extends State<MultiImagePickerWidget> {
  List<Uint8List> _pickedBytesList = [];
  List<String> _pickedExtensions = [];

  Future<void> _pickImages() async {
    final input = html.FileUploadInputElement()
      ..accept = 'image/*'
      ..multiple = true;

    input.click();

    await input.onChange.first;

    if (input.files == null || input.files!.isEmpty) return;

    final bytes = <Uint8List>[];
    final exts = <String>[];

    for (final file in input.files!) {
      final completer = Completer<Uint8List>();
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      reader.onLoad.listen((_) {
        completer.complete(Uint8List.fromList(reader.result as List<int>));
      });
      final data = await completer.future;
      bytes.add(data);
      exts.add(file.name.split('.').last);
    }

    setState(() {
      _pickedBytesList = bytes;
      _pickedExtensions = exts;
    });
    widget.onImagesPicked(bytes, exts);
  }

  @override
  Widget build(BuildContext context) {
    final all = [
      ...widget.existingUrls.map((url) => _ImageItem(url: url)),
      ..._pickedBytesList.map((b) => _ImageItem(bytes: b)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _pickImages,
              icon: Icon(
                Icons.add_photo_alternate_outlined,
                size: 16,
                color: AppTheme.primary,
              ),
              label: Text(
                'Add Images',
                style: TextStyle(color: AppTheme.primary, fontSize: 12),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (all.isEmpty)
          Container(
            height: 80.h,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Center(
              child: Text(
                'No images added',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
              ),
            ),
          )
        else
          SizedBox(
            height: 80.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: all.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final item = all[i];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.bytes != null
                      ? Image.memory(
                          item.bytes!,
                          width: 80,
                          height: 80.h,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          item.url!,
                          width: 80,
                          height: 80.h,
                          fit: BoxFit.cover,
                        ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ImageItem {
  final Uint8List? bytes;
  final String? url;
  _ImageItem({this.bytes, this.url});
}
