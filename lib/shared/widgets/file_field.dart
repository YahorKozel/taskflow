import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:taskflow/core/l10n/app_loc.dart';

class FileField extends StatelessWidget {
  final String? fileName;
  final String? filePath;
  final ValueChanged<PlatformFile?> onChanged;
  final String? label;

  const FileField({
    super.key,
    this.fileName,
    this.filePath,
    required this.onChanged,
    this.label,
  });

  Future<void> _pick() async {
    final res = await FilePicker.platform.pickFiles();
    if (res != null && res.files.isNotEmpty) {
      onChanged(res.files.first);
    }
  }

  void _clear() => onChanged(null);

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final hasFile = fileName != null && fileName!.isNotEmpty;

    return InkWell(
      onTap: _pick,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label ?? l.attachment,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasFile)
                IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: _clear,
                ),
              const Icon(Icons.attach_file),
              const SizedBox(width: 12),
            ],
          ),
        ),
        child: Text(
          hasFile ? fileName! : l.selectFile,
          style: !hasFile
              ? TextStyle(color: Theme.of(ctx).hintColor)
              : null,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
