class Note {
  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool isDone;
  final bool isPinned;

  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.isDone = false,
    this.isPinned = false,
  });

  Note copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    bool? isDone,
    bool? isPinned,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      isDone: isDone ?? this.isDone,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  /// True when [query] is empty or appears in the title or body.
  bool matches(String query) {
    final q = query.toLowerCase();
    return title.toLowerCase().contains(q) || body.toLowerCase().contains(q);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'updatedAt': updatedAt.toIso8601String(),
        'isDone': isDone,
        'isPinned': isPinned,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String, // a note without an id is damaged
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        updatedAt:
            DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
                DateTime.now(),
        isDone: json['isDone'] as bool? ?? false,
        isPinned: json['isPinned'] as bool? ?? false,
      );
}