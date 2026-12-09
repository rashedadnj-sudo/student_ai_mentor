enum TopicStatus { notStarted, inProgress, completed, needsRevision }

class SyllabusTopic {
  String id;
  String subject;
  String chapter;
  String title;
  TopicStatus status;

  SyllabusTopic({
    required this.id,
    required this.subject,
    required this.chapter,
    required this.title,
    this.status = TopicStatus.notStarted,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'chapter': chapter,
        'title': title,
        'status': status.index,
      };

  factory SyllabusTopic.fromJson(Map<String, dynamic> json) => SyllabusTopic(
        id: json['id'],
        subject: json['subject'],
        chapter: json['chapter'],
        title: json['title'],
        status: TopicStatus.values[json['status'] ?? 0],
      );
}

class RoutineTask {
  String id;
  String title;
  String timeSlot;
  bool isCompleted;
  bool isBreak;

  RoutineTask({
    required this.id,
    required this.title,
    required this.timeSlot,
    this.isCompleted = false,
    this.isBreak = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'timeSlot': timeSlot,
        'isCompleted': isCompleted,
        'isBreak': isBreak,
      };

  factory RoutineTask.fromJson(Map<String, dynamic> json) => RoutineTask(
        id: json['id'],
        title: json['title'],
        timeSlot: json['timeSlot'],
        isCompleted: json['isCompleted'] ?? false,
        isBreak: json['isBreak'] ?? false,
      );
}
