/// 일정 (`ScheduleResponse`). 시간은 서버가 준 시각(+09:00)을 그대로 담는다.
class Schedule {
  const Schedule({
    required this.id,
    required this.title,
    required this.memo,
    required this.startAt,
    required this.endAt,
    required this.allDay,
    required this.participantIds,
    required this.createdBy,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
    id: json['id'] as int,
    title: json['title'] as String,
    memo: json['memo'] as String?,
    startAt: DateTime.parse(json['startAt'] as String).toLocal(),
    endAt: DateTime.parse(json['endAt'] as String).toLocal(),
    allDay: json['allDay'] as bool,
    participantIds: (json['participantIds'] as List).cast<int>(),
    createdBy: json['createdBy'] as int,
  );

  final int id;
  final String title;
  final String? memo;
  final DateTime startAt;
  final DateTime endAt;
  final bool allDay;

  /// 비어 있으면 가족 모두의 일정이다.
  final List<int> participantIds;
  final int createdBy;

  /// [day](날짜만 본다)에 걸쳐 있는지.
  bool occursOn(DateTime day) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return startAt.isBefore(dayEnd) && !endAt.isBefore(dayStart);
  }
}

/// 가족의 생일 (`BirthdayResponse`). [date]는 그 달의 생일 날짜다.
class Birthday {
  const Birthday({
    required this.userId,
    required this.name,
    required this.date,
  });

  factory Birthday.fromJson(Map<String, dynamic> json) => Birthday(
    userId: json['userId'] as int,
    name: json['name'] as String,
    date: DateTime.parse(json['date'] as String),
  );

  final int userId;
  final String name;
  final DateTime date;
}

/// 한 달의 일정과 생일 (`MonthlyScheduleResponse`).
class MonthlySchedule {
  const MonthlySchedule({required this.schedules, required this.birthdays});

  factory MonthlySchedule.fromJson(Map<String, dynamic> json) =>
      MonthlySchedule(
        schedules: (json['schedules'] as List)
            .map((item) => Schedule.fromJson(item as Map<String, dynamic>))
            .toList(),
        birthdays: (json['birthdays'] as List)
            .map((item) => Birthday.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

  final List<Schedule> schedules;
  final List<Birthday> birthdays;

  List<Schedule> schedulesOn(DateTime day) =>
      schedules.where((s) => s.occursOn(day)).toList()
        ..sort((a, b) => a.startAt.compareTo(b.startAt));

  List<Birthday> birthdaysOn(DateTime day) => birthdays
      .where((b) => b.date.month == day.month && b.date.day == day.day)
      .toList();
}

/// 일정을 만들거나 고칠 때 보내는 값.
class ScheduleDraft {
  const ScheduleDraft({
    required this.title,
    required this.memo,
    required this.startAt,
    required this.endAt,
    required this.allDay,
    required this.participantIds,
  });

  final String title;
  final String memo;
  final DateTime startAt;
  final DateTime endAt;
  final bool allDay;
  final List<int> participantIds;

  /// 시각은 UTC(`Z`)로 보낸다. 서버는 같은 시각으로 읽는다.
  Map<String, Object> toJson() => {
    'title': title,
    'memo': memo,
    'startAt': startAt.toUtc().toIso8601String(),
    'endAt': endAt.toUtc().toIso8601String(),
    'allDay': allDay,
    'participantIds': participantIds,
  };
}
