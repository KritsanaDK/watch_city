class NotificationLog {
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime time;

  NotificationLog({
    required this.title,
    required this.body,
    required this.data,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'data': data,
    'time': time.toIso8601String(),
  };

  factory NotificationLog.fromJson(Map<String, dynamic> json) =>
      NotificationLog(
        title: json['title'],
        body: json['body'],
        data: Map<String, dynamic>.from(json['data'] ?? {}),
        time: DateTime.parse(json['time']),
      );
}
