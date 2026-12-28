import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/platform_bridge.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class UploadNoticeScreen extends StatefulWidget {
  const UploadNoticeScreen({super.key});

  @override
  State<UploadNoticeScreen> createState() => _UploadNoticeScreenState();
}

class _UploadNoticeScreenState extends State<UploadNoticeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _category = NoticeCategories.all.first;
  String _sourceLang = 'en';
  String _attachmentType = 'text';
  PickedAttachment? _attachment;
  bool _isUrgent = false;
  bool _autoTranslate = true;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile(String type) async {
    final picked = await PlatformBridge.pickAttachment(type);
    if (!mounted) return;
    if (picked == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No $type file selected (file picker opens natively on Android devices).',
          ),
        ),
      );
      return;
    }
    setState(() {
      _attachment = picked;
      _attachmentType = picked.isPdf ? 'pdf' : 'image';
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await context.read<AppState>().addNotice(
          title: _titleCtrl.text,
          body: _bodyCtrl.text,
          category: _category,
          sourceLanguage: _sourceLang,
          location: _locationCtrl.text,
          isUrgent: _isUrgent,
          attachmentType: _attachmentType,
          attachment: _attachment,
          autoTranslate: _autoTranslate,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notice published and community alerted!'),
        backgroundColor: AppTheme.brandGreen,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Community Notice')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'text', icon: Icon(Icons.notes_rounded), label: Text('Text')),
                ButtonSegment(value: 'image', icon: Icon(Icons.image_rounded), label: Text('Image')),
                ButtonSegment(
                  value: 'pdf',
                  icon: Icon(Icons.picture_as_pdf_rounded),
                  label: Text('PDF'),
                ),
              ],
              selected: {_attachmentType},
              onSelectionChanged: (s) {
                setState(() {
                  _attachmentType = s.first;
                  if (_attachmentType == 'text') _attachment = null;
                });
              },
            ),
            if (_attachmentType != 'text') ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _pickFile(_attachmentType),
                icon: Icon(
                  _attachmentType == 'pdf'
                      ? Icons.upload_file_rounded
                      : Icons.add_photo_alternate_rounded,
                ),
                label: Text(
                  _attachment == null
                      ? 'Select ${_attachmentType.toUpperCase()} Document'
                      : 'Replace ${_attachment!.name}',
                ),
              ),
              if (_attachment != null) ...[
                const SizedBox(height: 10),
                AttachmentPreviewCard(
                  type: _attachmentType,
                  name: _attachment!.name,
                  path: _attachment!.path,
                  sizeBytes: _attachment!.size,
                ),
              ],
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Notice Title',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 4) ? 'Enter a clear notice title' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _bodyCtrl,
              minLines: 4,
              maxLines: 7,
              decoration: const InputDecoration(
                labelText: 'Notice Content / Summary',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 10) ? 'Add notice details for residents' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: NoticeCategories.all
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _sourceLang,
              decoration: const InputDecoration(
                labelText: 'Original Language',
                prefixIcon: Icon(Icons.language_rounded),
              ),
              items: AppLanguage.supported
                  .map((l) => DropdownMenuItem(
                        value: l.code,
                        child: Text('${l.nativeName} (${l.name})'),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _sourceLang = v);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Neighbourhood / Venue',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter the location' : null,
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as Urgent Announcement'),
              subtitle: const Text('Highlight in red on resident dashboards'),
              value: _isUrgent,
              onChanged: (v) => setState(() => _isUrgent = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Auto-generate Regional Translations'),
              subtitle: const Text('Pre-translate into Tamil, Hindi, Malayalam & Telugu'),
              value: _autoTranslate,
              onChanged: (v) => setState(() => _autoTranslate = v),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: const Icon(Icons.publish_rounded),
              label: Text(_saving ? 'Publishing…' : 'Publish Notice'),
            ),
          ],
        ),
      ),
    );
  }
}
