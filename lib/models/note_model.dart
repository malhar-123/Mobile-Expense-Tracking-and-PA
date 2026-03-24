class NoteModel {
  final String id;
  final String title;
  final String content;
  final String section;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.section,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'section': section,
  };

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      section: json['section'],
    );
  }
}
