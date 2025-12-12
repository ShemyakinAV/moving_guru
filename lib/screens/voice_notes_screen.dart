import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import '../utils/app_colors.dart';
import '../models/voice_note.dart';
import '../models/box.dart';
import '../services/voice_note_service.dart';
import '../services/box_service.dart';

class VoiceNotesScreen extends StatefulWidget {
  const VoiceNotesScreen({super.key});

  @override
  State<VoiceNotesScreen> createState() => _VoiceNotesScreenState();
}

class _VoiceNotesScreenState extends State<VoiceNotesScreen> {
  final VoiceNoteService _voiceNoteService = VoiceNoteService();
  final BoxService _boxService = BoxService();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  List<VoiceNote> _voiceNotes = [];
  List<Box> _boxes = [];
  bool _isRecording = false;
  String? _recordingPath;
  String? _selectedBoxId;
  String _noteTitle = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final notes = await _voiceNoteService.getVoiceNotes();
    final boxes = await _boxService.getBoxes();
    setState(() {
      _voiceNotes = notes;
      _boxes = boxes;
    });
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final audioDir = await _voiceNoteService.getAudioDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        _recordingPath = '$audioDir/voice_note_$timestamp.m4a';
        
        await _audioRecorder.start(
          RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: _recordingPath!,
        );
        
        setState(() {
          _isRecording = true;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка записи: $e')),
      );
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
      });
      
      if (path != null) {
        _showSaveNoteDialog(path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка остановки записи: $e')),
      );
    }
  }

  void _showSaveNoteDialog(String path) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сохранить голосовую заметку'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Название заметки',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _noteTitle = value,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Привязать к коробке',
                border: OutlineInputBorder(),
              ),
              value: _selectedBoxId,
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Без привязки'),
                ),
                ..._boxes.map((box) => DropdownMenuItem(
                  value: box.id,
                  child: Text(box.name),
                )),
              ],
              onChanged: (value) => _selectedBoxId = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_noteTitle.trim().isNotEmpty) {
                await _saveVoiceNote(path);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveVoiceNote(String path) async {
    final note = VoiceNote(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      boxId: _selectedBoxId ?? '',
      filePath: path,
      title: _noteTitle.trim(),
      createdAt: DateTime.now(),
      duration: Duration.zero, // Можно добавить определение длительности
    );
    
    await _voiceNoteService.addVoiceNote(note);
    _loadData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Голосовая заметка сохранена!')),
    );
  }

  Future<void> _playVoiceNote(VoiceNote note) async {
    try {
      await _audioPlayer.play(DeviceFileSource(note.filePath));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка воспроизведения: $e')),
      );
    }
  }

  Future<void> _deleteVoiceNote(VoiceNote note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить заметку'),
        content: Text('Удалить "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _voiceNoteService.deleteVoiceNote(note.id);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Голосовые заметки'),
        backgroundColor: AppColors.primary,
      ),
      body: _voiceNotes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.mic_none,
                    size: 80,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Нет голосовых заметок',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Запишите свою первую заметку',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _voiceNotes.length,
              itemBuilder: (context, index) {
                final note = _voiceNotes[index];
                final box = _boxes.firstWhere(
                  (b) => b.id == note.boxId,
                  orElse: () => Box(
                    id: '',
                    name: 'Без привязки',
                    items: [],
                    status: '',
                    colorIndex: 0,
                  ),
                );
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.mic,
                        color: AppColors.accent,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      note.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Коробка: ${box.name}',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Создано: ${_formatDate(note.createdAt)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _playVoiceNote(note),
                          icon: const Icon(Icons.play_arrow),
                          color: AppColors.primary,
                        ),
                        IconButton(
                          onPressed: () => _deleteVoiceNote(note),
                          icon: const Icon(Icons.delete),
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isRecording ? _stopRecording : _startRecording,
        backgroundColor: _isRecording ? AppColors.error : AppColors.accent,
        child: Icon(
          _isRecording ? Icons.stop : Icons.mic,
          color: Colors.white,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

