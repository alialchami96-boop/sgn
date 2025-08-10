class Student {
  String name;
  int oral;
  int homework;
  int activity;
  int study1;
  int study2;
  int exam;

  Student({
    required this.name,
    required this.oral,
    required this.homework,
    required this.activity,
    required this.study1,
    required this.study2,
    required this.exam,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'oral': oral,
        'homework': homework,
        'activity': activity,
        'study1': study1,
        'study2': study2,
        'exam': exam,
      };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        name: json['name'],
        oral: json['oral'],
        homework: json['homework'],
        activity: json['activity'],
        study1: json['study1'],
        study2: json['study2'],
        exam: json['exam'],
      );
}
