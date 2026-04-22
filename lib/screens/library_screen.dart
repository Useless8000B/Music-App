import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:music_app/screens/playlist_detail_screen.dart';
import 'package:music_app/widgets/appbar_widget.dart';
import 'package:permission_handler/permission_handler.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<File> _songs = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    final status = await Permission.audio.request().isGranted
        ? true
        : await Permission.storage.request().isGranted;

    if (!status) {
      setState(() {
        _error = "Storage permission denied.";
        _isLoading = false;
      });
      return;
    }

    final musicDir = Directory('/storage/emulated/0/Music');

    if (!await musicDir.exists()) {
      setState(() {
        _error = "No /Music folder found on this device.";
        _isLoading = false;
      });
      return;
    }

    final files =
        musicDir
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) => [
                '.mp3',
                '.flac',
                '.m4a',
                '.aac',
                '.ogg',
                '.wav',
              ].any((ext) => f.path.toLowerCase().endsWith(ext)),
            )
            .toList()
          ..sort((a, b) => _getTitle(a).compareTo(_getTitle(b)));

    setState(() {
      _songs = files;
      _isLoading = false;
    });
  }

  String _getTitle(File file) {
    return file.path.split('/').last.replaceAll(RegExp(r'\.[^.]+$'), '');
  }

  String _getFolder(File file) {
    final parts = file.path.split('/');
    return parts.length > 1 ? parts[parts.length - 2] : 'Music';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppbarWidget(label: "Your Library"),
      body: Column(
        children: [
          _buildFilterRow(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(TablerIcons.music_off, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 12),
            TextButton(onPressed: _loadSongs, child: const Text("Retry")),
          ],
        ),
      );
    }

    if (_songs.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(TablerIcons.music_off, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text(
              "No music found in /Music",
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: _songs.length,
      itemBuilder: (context, index) {
        final song = _songs[index];
        final title = _getTitle(song);
        final subtitle = _getFolder(song);

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PlaylistDetailScreen(
                  title: title,
                  imageUrl: '',
                  subtitle: subtitle,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(TablerIcons.music, color: Colors.white54),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(TablerIcons.pin, size: 20, color: Colors.grey[400]),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildChip("Musics", isSelected: true),
          _buildChip("Artists"),
          _buildChip("Albums"),
          _buildChip("Podcasts"),
        ],
      ),
    );
  }

  Widget _buildChip(String label, {bool isSelected = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF5271FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? const Color(0xFF5271FF) : Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
