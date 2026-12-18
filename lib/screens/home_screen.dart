import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../helpers/database_helper.dart';
import '../models/note_model.dart';

const _categories = ['Pribadi', 'Kuliah', 'Ide'];
const _ink = Color(0xFF25352D);
const _green = Color(0xFF54745D);

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final Future<List<Note>> Function()? notesLoader;
  final Future<int> Function(Note)? noteCreator;
  final Future<int> Function(Note)? noteUpdater;
  final Future<int> Function(int)? noteDeleter;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    this.notesLoader,
    this.noteCreator,
    this.noteUpdater,
    this.noteDeleter,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Note>> _notesFuture;
  late final Future<String> _quoteFuture;
  final _searchController = TextEditingController();
  final _picker = ImagePicker();
  String _query = '';
  String _category = 'Semua';
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _notesFuture = _loadNotes();
    _quoteFuture = _fetchMotivationalQuote();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<String> _fetchMotivationalQuote() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return 'Berikan ruang untuk ide tumbuh.';
  }

  void _reloadNotes() {
    setState(() => _notesFuture = _loadNotes());
  }

  Future<void> _refreshNotes() async {
    final nextNotes = _loadNotes();
    setState(() => _notesFuture = nextNotes);
    await nextNotes;
  }

  Future<List<Note>> _loadNotes() =>
      widget.notesLoader?.call() ?? DatabaseHelper.instance.getAllNotes();

  Future<int> _createNote(Note note) =>
      widget.noteCreator?.call(note) ??
      DatabaseHelper.instance.createNote(note);

  Future<int> _updateNote(Note note) =>
      widget.noteUpdater?.call(note) ??
      DatabaseHelper.instance.updateNote(note);

  Future<int> _removeNote(int id) =>
      widget.noteDeleter?.call(id) ?? DatabaseHelper.instance.deleteNote(id);

  List<Note> _filterNotes(List<Note> notes) {
    final query = _query.trim().toLowerCase();
    return notes.where((note) {
      final matchesQuery =
          query.isEmpty ||
          note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query);
      final matchesCategory =
          _category == 'Semua' || note.category == _category;
      return matchesQuery &&
          matchesCategory &&
          (!_favoritesOnly || note.isFavorite);
    }).toList();
  }

  Future<void> _openEditor({Note? note}) async {
    final title = TextEditingController(text: note?.title ?? '');
    final content = TextEditingController(text: note?.content ?? '');
    var category = note?.category ?? 'Pribadi';
    var imagePath = note?.imagePath;
    var isFavorite = note?.isFavorite ?? false;
    var busy = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(note == null ? 'Catatan baru' : 'Ubah catatan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Judul',
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: content,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Apa yang ingin kamu catat?',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.sell_outlined),
                  ),
                  items: _categories
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setDialogState(() => category = value ?? 'Pribadi'),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Simpan sebagai favorit'),
                  value: isFavorite,
                  onChanged: (value) =>
                      setDialogState(() => isFavorite = value),
                ),
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () async => _choosePhoto(
                          dialogContext,
                          setDialogState,
                          (value) => imagePath = value,
                          () => busy,
                          (value) => busy = value,
                        ),
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    busy
                        ? 'Memproses foto...'
                        : imagePath == null
                        ? 'Lampirkan foto'
                        : 'Ganti foto',
                  ),
                ),
                if (imagePath != null && File(imagePath!).existsSync()) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(imagePath!),
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton.icon(
              onPressed: busy
                  ? null
                  : () async {
                      if (title.text.trim().isEmpty) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Judul catatan perlu diisi.'),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => busy = true);
                      try {
                        final updated = Note(
                          id: note?.id,
                          title: title.text.trim(),
                          content: content.text.trim(),
                          createdAt:
                              note?.createdAt ??
                              DateTime.now().toIso8601String(),
                          imagePath: imagePath,
                          category: category,
                          isFavorite: isFavorite,
                        );
                        if (note == null) {
                          await _createNote(updated);
                        } else {
                          await _updateNote(updated);
                          if (note.imagePath != null &&
                              note.imagePath != updated.imagePath) {
                            await _deletePhoto(note.imagePath!);
                          }
                        }
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);
                        _reloadNotes();
                      } catch (_) {
                        if (dialogContext.mounted) {
                          setDialogState(() => busy = false);
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Catatan gagal disimpan. Coba lagi.',
                              ),
                            ),
                          );
                        }
                      }
                    },
              icon: const Icon(Icons.check),
              label: Text(busy ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
    title.dispose();
    content.dispose();
  }

  Future<void> _choosePhoto(
    BuildContext dialogContext,
    StateSetter setDialogState,
    ValueChanged<String?> setPath,
    bool Function() isBusy,
    ValueChanged<bool> setBusy,
  ) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: dialogContext,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil dengan kamera'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !dialogContext.mounted) return;
    setDialogState(() => setBusy(true));
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1800,
      );
      if (picked == null) return;
      final appDirectory = await getApplicationDocumentsDirectory();
      final photos = Directory(p.join(appDirectory.path, 'journal_photos'));
      await photos.create(recursive: true);
      final destination = p.join(
        photos.path,
        '${DateTime.now().microsecondsSinceEpoch}${p.extension(picked.path)}',
      );
      final saved = await File(picked.path).copy(destination);
      if (dialogContext.mounted) setDialogState(() => setPath(saved.path));
    } catch (_) {
      if (dialogContext.mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(
            content: Text(
              'Foto tidak dapat diakses. Periksa izin kamera atau galeri perangkat.',
            ),
          ),
        );
      }
    } finally {
      if (dialogContext.mounted && isBusy()) {
        setDialogState(() => setBusy(false));
      }
    }
  }

  Future<void> _deletePhoto(String path) async {
    try {
      final photo = File(path);
      if (await photo.exists()) await photo.delete();
    } on FileSystemException {
      // Catatan sudah tersimpan; file yang tertinggal tidak mengubah data.
    }
  }

  Future<void> _toggleFavorite(Note note) async {
    try {
      await _updateNote(
        Note(
          id: note.id,
          title: note.title,
          content: note.content,
          createdAt: note.createdAt,
          imagePath: note.imagePath,
          category: note.category,
          isFavorite: !note.isFavorite,
        ),
      );
      _reloadNotes();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Favorit gagal diperbarui.')),
        );
      }
    }
  }

  Future<void> _deleteNote(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('“${note.title}” akan dihapus dari jurnal.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || note.id == null) return;
    try {
      await _removeNote(note.id!);
      _reloadNotes();
      if (note.imagePath != null) {
        await _deletePhoto(note.imagePath!);
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Catatan dihapus.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Catatan gagal dihapus.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 22,
        title: Row(
          children: [
            const Icon(Icons.auto_stories_rounded, color: _green),
            const SizedBox(width: 10),
            Text(
              'Ruang Jurnal',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Gunakan mode terang' : 'Gunakan mode gelap',
            onPressed: () => widget.onThemeChanged(!isDark),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: FutureBuilder<List<Note>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorState(onRetry: _reloadNotes);
          }
          final notes = snapshot.data ?? [];
          final visibleNotes = _filterNotes(notes);
          return RefreshIndicator(
            onRefresh: _refreshNotes,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                _WelcomeCard(
                  noteCount: notes.length,
                  favoriteCount: notes.where((note) => note.isFavorite).length,
                ),
                const SizedBox(height: 18),
                FutureBuilder<String>(
                  future: _quoteFuture,
                  builder: (context, quote) => _QuoteStrip(
                    loading: quote.connectionState == ConnectionState.waiting,
                    quote: quote.data,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Catatanmu',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isDark ? null : _ink,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Cari judul atau isi catatan',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label: 'Semua',
                        selected: _category == 'Semua' && !_favoritesOnly,
                        onTap: () => setState(() {
                          _category = 'Semua';
                          _favoritesOnly = false;
                        }),
                      ),
                      _FilterChip(
                        label: 'Favorit',
                        icon: Icons.favorite,
                        selected: _favoritesOnly,
                        onTap: () => setState(() {
                          _favoritesOnly = !_favoritesOnly;
                          _category = 'Semua';
                        }),
                      ),
                      ..._categories.map(
                        (value) => _FilterChip(
                          label: value,
                          selected: _category == value,
                          onTap: () => setState(() {
                            _category = value;
                            _favoritesOnly = false;
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (visibleNotes.isEmpty)
                  _EmptyState(hasNotes: notes.isNotEmpty, onAdd: _openEditor)
                else
                  ...visibleNotes.map(
                    (note) => _NoteCard(
                      note: note,
                      onTap: () => _openEditor(note: note),
                      onFavorite: () => _toggleFavorite(note),
                      onDelete: () => _deleteNote(note),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        backgroundColor: _green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Catatan baru'),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  final int noteCount;
  final int favoriteCount;
  const _WelcomeCard({required this.noteCount, required this.favoriteCount});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF526F59), Color(0xFF304A3A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${today.day} ${months[today.month - 1]} ${today.year}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 14),
          const Text(
            'Simpan hal-hal\nyang berarti.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              height: 1.16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _StatPill(icon: Icons.notes_rounded, label: '$noteCount catatan'),
              const SizedBox(width: 8),
              _StatPill(
                icon: Icons.favorite_rounded,
                label: '$favoriteCount favorit',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatPill({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 15),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _QuoteStrip extends StatelessWidget {
  final bool loading;
  final String? quote;
  const _QuoteStrip({required this.loading, this.quote});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    decoration: BoxDecoration(
      color: const Color(0xFFE8EDE5),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        const Icon(Icons.spa_outlined, color: _green),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            loading
                ? 'Menyiapkan pengingat hari ini...'
                : quote ?? 'Tarik napas, lalu mulai lagi.',
            style: const TextStyle(color: _ink, fontStyle: FontStyle.italic),
          ),
        ),
        if (loading)
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    ),
  );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: FilterChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: icon == null ? null : Icon(icon, size: 16),
      label: Text(label),
      showCheckmark: false,
      labelStyle: TextStyle(
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedColor: const Color(0xFFDCE8DC),
      side: BorderSide.none,
    ),
  );
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;
  const _NoteCard({
    required this.note,
    required this.onTap,
    required this.onFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage =
        note.imagePath != null && File(note.imagePath!).existsSync();
    final date = DateTime.tryParse(note.createdAt);
    final dateLabel = date == null
        ? note.createdAt
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasImage)
              Image.file(
                File(note.imagePath!),
                width: double.infinity,
                height: 170,
                fit: BoxFit.cover,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 10, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EDE5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          note.category,
                          style: const TextStyle(
                            color: _green,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: note.isFavorite
                            ? 'Hapus dari favorit'
                            : 'Tambah ke favorit',
                        onPressed: onFavorite,
                        icon: Icon(
                          note.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: note.isFavorite ? Colors.redAccent : null,
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Opsi catatan',
                        onSelected: (value) {
                          if (value == 'edit') onTap();
                          if (value == 'delete') onDelete();
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Ubah catatan'),
                          ),
                          PopupMenuItem(value: 'delete', child: Text('Hapus')),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? null
                          : _ink,
                    ),
                  ),
                  if (note.content.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      note.content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14, color: _green),
                      const SizedBox(width: 5),
                      Text(
                        dateLabel,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasNotes;
  final VoidCallback onAdd;
  const _EmptyState({required this.hasNotes, required this.onAdd});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
    child: Column(
      children: [
        Icon(
          hasNotes ? Icons.search_off_rounded : Icons.menu_book_rounded,
          size: 48,
          color: _green.withValues(alpha: .7),
        ),
        const SizedBox(height: 12),
        Text(
          hasNotes ? 'Tidak ada catatan yang cocok' : 'Mulai jurnal pertamamu',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          hasNotes
              ? 'Coba kata kunci atau filter lain.'
              : 'Catat ide, cerita, atau hal kecil hari ini.',
          textAlign: TextAlign.center,
        ),
        if (!hasNotes) ...[
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Buat catatan'),
          ),
        ],
      ],
    ),
  );
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 46),
          const SizedBox(height: 10),
          const Text('Jurnal belum dapat dimuat.'),
          const SizedBox(height: 10),
          FilledButton.tonal(
            onPressed: onRetry,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    ),
  );
}
