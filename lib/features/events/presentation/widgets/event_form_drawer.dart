import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/event_repository_impl.dart';
import '../../domain/event_model.dart';

class EventFormDrawer extends ConsumerStatefulWidget {
  final EventModel? event;
  final VoidCallback onClose;

  const EventFormDrawer({super.key, this.event, required this.onClose});

  @override
  ConsumerState<EventFormDrawer> createState() => _EventFormDrawerState();
}

class _EventFormDrawerState extends ConsumerState<EventFormDrawer> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;
  late final TextEditingController _priceController;
  late final TextEditingController _registrationLinkController;
  late DateTime _eventDateTime;
  Uint8List? _imageBytes;
  String? _imageName;
  String? _imageContentType;
  late bool _isPaid;
  bool _removeImage = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.event?.title ?? '');
    _locationController = TextEditingController(
      text: widget.event?.location ?? '',
    );
    _notesController = TextEditingController(text: widget.event?.notes ?? '');
    _priceController = TextEditingController(
      text: widget.event?.price?.toString() ?? '',
    );
    _registrationLinkController = TextEditingController(
      text: widget.event?.registrationLink ?? '',
    );
    _isPaid = widget.event?.price != null;
    _eventDateTime =
        widget.event?.eventDateTime ??
        DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    _priceController.dispose();
    _registrationLinkController.dispose();
    super.dispose();
  }

  Future<void> _selectImage() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      if (file.size >= 10 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Choose an image smaller than 10 MB.')),
        );
        return;
      }
      final extension = file.extension?.toLowerCase();
      const supportedTypes = {'jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp'};
      if (extension == null || !supportedTypes.contains(extension)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Choose a JPG, PNG, WEBP, GIF, or BMP image.'),
          ),
        );
        return;
      }
      if (file.bytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not read the selected image.')),
          );
        }
        return;
      }
      setState(() {
        _imageBytes = file.bytes;
        _imageName = file.name;
        _removeImage = false;
        _imageContentType = extension == 'jpg' || extension == 'jpeg'
            ? 'image/jpeg'
            : 'image/$extension';
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to select image: $error'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _removeSelectedImage() {
    setState(() {
      _imageBytes = null;
      _imageName = null;
      _imageContentType = null;
      _removeImage = true;
    });
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _eventDateTime,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    setState(() {
      _eventDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        _eventDateTime.hour,
        _eventDateTime.minute,
      );
    });
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_eventDateTime),
    );
    if (time == null || !mounted) return;
    setState(() {
      _eventDateTime = DateTime(
        _eventDateTime.year,
        _eventDateTime.month,
        _eventDateTime.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final event = EventModel(
      id: widget.event?.id ?? '',
      title: _titleController.text.trim(),
      eventDateTime: _eventDateTime,
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
      price: _isPaid ? double.parse(_priceController.text.trim()) : null,
      registrationLink: _registrationLinkController.text.trim().isEmpty
          ? null
          : _registrationLinkController.text.trim(),
      imageUrl: widget.event?.imageUrl,
      imageStoragePath: widget.event?.imageStoragePath,
      createdAt: widget.event?.createdAt,
    );

    try {
      await ref
          .read(eventRepositoryProvider)
          .saveEvent(
            event,
            imageBytes: _imageBytes,
            imageContentType: _imageContentType,
            removeImage: _removeImage,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.event == null ? 'Event created.' : 'Event updated.',
          ),
        ),
      );
      widget.onClose();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is StateError
                ? error.message.toString()
                : 'Unable to save event: $error',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final hasSavedImage =
        event?.imageUrl?.trim().isNotEmpty == true ||
        event?.imageStoragePath?.isNotEmpty == true;
    final hasImage = _imageBytes != null || (hasSavedImage && !_removeImage);
    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    event == null ? 'Create event' : 'Edit event',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: _isSaving ? null : widget.onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Event details',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Event name',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter an event name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _locationController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      prefixIcon: Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a location'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _isPaid ? 'paid' : 'free',
                    decoration: const InputDecoration(
                      labelText: 'Pricing',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'free', child: Text('Free')),
                      DropdownMenuItem(value: 'paid', child: Text('Paid')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _isPaid = value == 'paid');
                      }
                    },
                  ),
                  if (_isPaid) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixText: '\$ ',
                        hintText: '100.00',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (!_isPaid) return null;
                        final price = double.tryParse(value?.trim() ?? '');
                        return price == null || price <= 0
                            ? 'Enter a price greater than 0'
                            : null;
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _registrationLinkController,
                    keyboardType: TextInputType.url,
                    textCapitalization: TextCapitalization.none,
                    decoration: const InputDecoration(
                      labelText: 'Registration link',
                      hintText: 'https://example.com/register',
                      prefixIcon: Icon(Icons.link),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      final link = value?.trim() ?? '';
                      if (link.isEmpty) return null;
                      final uri = Uri.tryParse(link);
                      return uri != null &&
                              (uri.scheme == 'http' || uri.scheme == 'https') &&
                              uri.host.isNotEmpty
                          ? null
                          : 'Enter a valid http or https link';
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _selectDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            DateFormat.yMMMd().format(_eventDateTime),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _selectTime,
                          icon: const Icon(Icons.schedule),
                          label: Text(DateFormat.jm().format(_eventDateTime)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Event image',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  _EventImagePreview(
                    event: event,
                    imageBytes: _imageBytes,
                    hideSavedImage: _removeImage,
                    onTap: _selectImage,
                  ),
                  if (_imageName != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _imageName!,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: _selectImage,
                        icon: const Icon(Icons.upload_outlined),
                        label: Text(
                          hasImage ? 'Change image' : 'Choose an image',
                        ),
                      ),
                      if (hasImage)
                        TextButton.icon(
                          onPressed: _removeSelectedImage,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove image'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesController,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 4,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Instructions or special notes',
                      hintText: 'Add any helpful details for attendees',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSaving ? null : widget.onClose,
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'Saving...' : 'Save event'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventImagePreview extends StatefulWidget {
  final EventModel? event;
  final Uint8List? imageBytes;
  final bool hideSavedImage;
  final VoidCallback onTap;

  const _EventImagePreview({
    required this.event,
    required this.imageBytes,
    required this.hideSavedImage,
    required this.onTap,
  });

  @override
  State<_EventImagePreview> createState() => _EventImagePreviewState();
}

class _EventImagePreviewState extends State<_EventImagePreview> {
  Future<String>? _storageImageUrl;

  @override
  void initState() {
    super.initState();
    _updateStorageImageUrl();
  }

  @override
  void didUpdateWidget(covariant _EventImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.event?.imageStoragePath != widget.event?.imageStoragePath ||
        oldWidget.event?.imageUrl != widget.event?.imageUrl) {
      _updateStorageImageUrl();
    }
  }

  void _updateStorageImageUrl() {
    final path = widget.event?.imageStoragePath;
    if (path == null || path.trim().isEmpty) {
      _storageImageUrl = null;
      return;
    }

    final normalizedPath = path.trim();
    final storage = FirebaseStorage.instance;
    final reference =
        normalizedPath.startsWith('gs://') ||
            normalizedPath.startsWith('https://') ||
            normalizedPath.startsWith('http://')
        ? storage.refFromURL(normalizedPath)
        : storage.ref(normalizedPath);
    _storageImageUrl = reference.getDownloadURL();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.event?.imageUrl?.trim();
    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 190,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: widget.imageBytes != null
            ? Image.memory(widget.imageBytes!, fit: BoxFit.cover)
            : !widget.hideSavedImage && imageUrl != null && imageUrl.isNotEmpty
            ? _networkImage(imageUrl, tryStorageFallback: true)
            : widget.hideSavedImage
            ? _imagePlaceholder()
            : _buildStorageImage(),
      ),
    );
  }

  Widget _networkImage(String url, {required bool tryStorageFallback}) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => tryStorageFallback
          ? _buildStorageImage()
          : _imageError(error.toString()),
    );
  }

  Widget _buildStorageImage() {
    final storageImageUrl = _storageImageUrl;
    if (storageImageUrl == null) return _imagePlaceholder();

    return FutureBuilder<String>(
      future: storageImageUrl,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _imageError(snapshot.error.toString());
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return _networkImage(snapshot.data!, tryStorageFallback: false);
      },
    );
  }

  Widget _imagePlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 40,
          color: AppColors.textSecondary,
        ),
        SizedBox(height: 8),
        Text(
          'Choose a cover image',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _imageError(String error) {
    final isBrowserFetchError = error.contains('statusCode: 0');
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.broken_image_outlined,
          size: 36,
          color: AppColors.danger,
        ),
        const SizedBox(height: 8),
        Text(
          isBrowserFetchError
              ? 'The browser blocked the image request. Check the Firebase '
                    'Storage bucket CORS settings for this app origin.'
              : 'Could not load saved image: $error',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}
