class VoiceNote {
  final String id;
  final String boxId;
  final String filePath;
  final String title;
  final DateTime createdAt;
  final Duration duration;

  VoiceNote({
    required this.id,
    required this.boxId,
    required this.filePath,
    required this.title,
    required this.createdAt,
    required this.duration,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'boxId': boxId,
      'filePath': filePath,
      'title': title,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'duration': duration.inMilliseconds,
    };
  }

  factory VoiceNote.fromJson(Map<String, dynamic> json) {
    return VoiceNote(
      id: json['id'],
      boxId: json['boxId'],
      filePath: json['filePath'],
      title: json['title'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      duration: Duration(milliseconds: json['duration']),
    );
  }
}

