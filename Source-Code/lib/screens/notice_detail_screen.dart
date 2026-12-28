import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/platform_bridge.dart';
import '../services/translation_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class NoticeDetailScreen extends StatefulWidget {
  final CommunityNotice notice;
  final bool openVoiceTranslator;

  const NoticeDetailScreen({
    super.key,
    required this.notice,
    this.openVoiceTranslator = false,
  });

  @override
  State<NoticeDetailScreen> createState() => _NoticeDetailScreenState();
}

class _NoticeDetailScreenState extends State<NoticeDetailScreen> {
  late String _targetLang;
  NoticeTranslation? _translation;
  bool _showOriginal = false;
  bool _speaking = false;
  final _voiceInputCtrl = TextEditingController();
  String _voiceTranslated = '';

  @override
  void initState() {
    super.initState();
    _targetLang = context.read<AppState>().selectedLanguage;
    _loadTranslation(_targetLang);
  }

  @override
  void dispose() {
    PlatformBridge.stopSpeaking();
    _voiceInputCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTranslation(String langCode) async {
    final tr = await context.read<AppState>().translateNotice(widget.notice, langCode);
    if (!mounted) return;
    setState(() {
      _targetLang = langCode;
      _translation = tr;
    });
  }

  Future<void> _speakCurrent() async {
    if (_speaking) {
      await PlatformBridge.stopSpeaking();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    final text = _showOriginal
        ? '${widget.notice.title}. ${widget.notice.body}'
        : '${_translation?.translatedTitle ?? widget.notice.title}. ${_translation?.translatedBody ?? widget.notice.body}';
    final locale = _showOriginal
        ? AppLanguage.byCode(widget.notice.sourceLanguage).localeTag
        : AppLanguage.byCode(_targetLang).localeTag;

    setState(() => _speaking = true);
    final res = await PlatformBridge.speakText(text, locale);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    if (!res.ok) setState(() => _speaking = false);
  }

  Future<void> _listenAndTranslate() async {
    final res = await PlatformBridge.listenSpeech(
      AppLanguage.byCode(widget.notice.sourceLanguage).localeTag,
    );
    if (!mounted) return;
    if (res.ok && res.text.isNotEmpty) {
      _voiceInputCtrl.text = res.text;
      setState(() {
        _voiceTranslated = TranslationService.translateText(res.text, _targetLang);
      });
    } else if (res.message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  Future<void> _editTranslationDialog() async {
    final titleCtrl = TextEditingController(
      text: _translation?.translatedTitle ?? widget.notice.title,
    );
    final bodyCtrl = TextEditingController(
      text: _translation?.translatedBody ?? widget.notice.body,
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Refine ${AppLanguage.byCode(_targetLang).name} Translation'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Translated Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyCtrl,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Translated Content'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true && mounted) {
      await context.read<AppState>().saveCustomTranslation(
            notice: widget.notice,
            languageCode: _targetLang,
            title: titleCtrl.text,
            body: bodyCtrl.text,
          );
      await _loadTranslation(_targetLang);
    }
    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.notice;
    final lang = AppLanguage.byCode(_targetLang);
    final displayTitle = _showOriginal ? n.title : (_translation?.translatedTitle ?? n.title);
    final displayBody = _showOriginal ? n.body : (_translation?.translatedBody ?? n.body);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notice Details'),
        actions: [
          IconButton(
            tooltip: 'Edit translation',
            onPressed: _editTranslationDialog,
            icon: const Icon(Icons.edit_note_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Language & View controls
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.translate_rounded, color: AppTheme.brandBlue),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Translation Language',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.arrow_drop_down_rounded, size: 18),
                        label: Text('${lang.nativeName} (${lang.name})'),
                        onPressed: () async {
                          final picked = await showLanguagePickerSheet(
                            context,
                            currentCode: _targetLang,
                            title: 'Translate Notice Into',
                          );
                          if (picked != null) {
                            await _loadTranslation(picked);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('Translated')),
                            ButtonSegment(value: true, label: Text('Original')),
                          ],
                          selected: {_showOriginal},
                          onSelectionChanged: (s) => setState(() => _showOriginal = s.first),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.tonalIcon(
                        onPressed: _speakCurrent,
                        icon: Icon(
                          _speaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                        ),
                        label: Text(_speaking ? 'Stop' : 'Listen'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Notice content card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      CategoryBadge(label: n.category),
                      if (n.isUrgent) const StatusChip(status: 'Urgent'),
                      if (!_showOriginal && (_translation?.verifiedByAdmin ?? false))
                        const StatusChip(status: 'Verified'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayTitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800, height: 1.25),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayBody,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text(n.location)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text('Posted by ${n.authorName} • ${n.createdAt}')),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (n.attachmentType != 'text') ...[
            const SizedBox(height: 14),
            AttachmentPreviewCard(
              type: n.attachmentType,
              name: n.attachmentName,
              path: n.attachmentPath,
              sizeBytes: n.attachmentSize,
            ),
          ],

          const SizedBox(height: 18),
          // Voice Input & Instant Phrase Translator (Prompt 11)
          Card(
            color: AppTheme.brandGreenSoft.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark ? 0.14 : 0.7,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.mic_rounded, color: AppTheme.brandGreen),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Voice Input & Phrase Translator',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Speak or type any line from this notice to translate into ${lang.name} and play aloud.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _voiceInputCtrl,
                    minLines: 2,
                    maxLines: 3,
                    onChanged: (v) {
                      setState(() {
                        _voiceTranslated = v.trim().isEmpty
                            ? ''
                            : TranslationService.translateText(v, _targetLang);
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'e.g., Free health camp on Sunday morning',
                      suffixIcon: IconButton(
                        tooltip: 'Speak using microphone',
                        onPressed: _listenAndTranslate,
                        icon: const Icon(Icons.mic_rounded, color: AppTheme.brandBlue),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_voiceTranslated.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${lang.nativeName} Translation:',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.brandGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(_voiceTranslated, style: const TextStyle(fontSize: 15)),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () async {
                                final res = await PlatformBridge.speakText(
                                  _voiceTranslated,
                                  lang.localeTag,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(res.message)),
                                );
                              },
                              icon: const Icon(Icons.volume_up_rounded, size: 18),
                              label: const Text('Speak Translation'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
