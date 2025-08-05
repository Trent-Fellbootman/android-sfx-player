import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../models/sfx_item.dart';
import '../services/sfx_manager.dart';

class EditSfxScreen extends StatefulWidget {
  final SfxItem sfxItem;

  const EditSfxScreen({super.key, required this.sfxItem});

  @override
  State<EditSfxScreen> createState() => _EditSfxScreenState();
}

class _EditSfxScreenState extends State<EditSfxScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _lightDurationController;
  late final TextEditingController _lightDelayController;

  String? _audioPath;
  String? _imagePath;
  bool _hasLightFx = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill form with existing data
    _nameController = TextEditingController(text: widget.sfxItem.name);
    _lightDurationController = TextEditingController(
      text: widget.sfxItem.lightDurationMs.toString(),
    );
    _lightDelayController = TextEditingController(
      text: widget.sfxItem.lightDelayMs.toString(),
    );
    _audioPath = widget.sfxItem.audioPath;
    _imagePath = widget.sfxItem.imagePath;
    _hasLightFx = widget.sfxItem.hasLightFx;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lightDurationController.dispose();
    _lightDelayController.dispose();
    super.dispose();
  }

  Future<void> _pickAudioFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _audioPath = result.files.single.path!;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking audio file: $e')));
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _imagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
      }
    }
  }

  Future<void> _updateSfx() async {
    if (!_formKey.currentState!.validate()) return;
    if (_audioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an audio file')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final durationMs =
          double.tryParse(_lightDurationController.text) ?? 1000.0;
      final delayMs = double.tryParse(_lightDelayController.text) ?? 0.0;
      final updatedSfx = widget.sfxItem.copyWith(
        name: _nameController.text.trim(),
        audioPath: _audioPath!,
        imagePath: _imagePath,
        hasLightFx: _hasLightFx,
        lightDurationMicroseconds: (durationMs * 1000).round(),
        lightDelayMicroseconds: (delayMs * 1000).round(),
      );

      await SfxManager().updateSfxItem(updatedSfx);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SFX updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating SFX: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit "${widget.sfxItem.name}"'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Name field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'SFX Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Audio file selection
              Card(
                child: ListTile(
                  leading: const Icon(Icons.audiotrack),
                  title: Text(
                    _audioPath == widget.sfxItem.audioPath
                        ? 'Current Audio File'
                        : 'New Audio Selected',
                  ),
                  subtitle: Text(
                    _audioPath!.split('/').last,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: _pickAudioFile,
                ),
              ),
              const SizedBox(height: 16),

              // Image selection
              Card(
                child: ListTile(
                  leading: const Icon(Icons.image),
                  title: Text(
                    _imagePath == null
                        ? 'Select Cover Image (Optional)'
                        : _imagePath == widget.sfxItem.imagePath
                        ? 'Current Cover Image'
                        : 'New Image Selected',
                  ),
                  subtitle: _imagePath != null
                      ? Text(
                          _imagePath!.split('/').last,
                          style: const TextStyle(fontSize: 12),
                        )
                      : const Text('Tap to choose cover image'),
                  trailing: _imagePath != null
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () =>
                                  setState(() => _imagePath = null),
                            ),
                            const Icon(Icons.arrow_forward_ios),
                          ],
                        )
                      : const Icon(Icons.arrow_forward_ios),
                  onTap: _pickImage,
                ),
              ),
              const SizedBox(height: 16),

              // Light FX settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Light Effects',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Enable flashlight'),
                        subtitle: const Text(
                          'Flash device light when playing SFX',
                        ),
                        value: _hasLightFx,
                        onChanged: (value) =>
                            setState(() => _hasLightFx = value),
                      ),
                      if (_hasLightFx) ...[
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _lightDurationController,
                          decoration: const InputDecoration(
                            labelText: 'Flash Duration (ms)',
                            border: OutlineInputBorder(),
                            suffixText: 'milliseconds',
                            helperText:
                                'Supports decimal values (e.g., 1.5, 0.1, 0.001)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter duration';
                            }
                            final duration = double.tryParse(value);
                            if (duration == null || duration < 0.001) {
                              return 'Duration must be at least 0.001 ms (1 microsecond)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _lightDelayController,
                          decoration: const InputDecoration(
                            labelText: 'Flash Delay (ms)',
                            border: OutlineInputBorder(),
                            suffixText: 'milliseconds',
                            helperText:
                                'Time to wait before starting flashlight (0 = no delay)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter delay';
                            }
                            final delay = double.tryParse(value);
                            if (delay == null || delay < 0) {
                              return 'Delay must be 0 or greater';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Update button
              ElevatedButton(
                onPressed: _isLoading ? null : _updateSfx,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Update SFX', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
