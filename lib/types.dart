import 'dart:ui';

class TaskType {
  final String name;
   bool isDone;

  TaskType({required this.name, required this.isDone});

  Map<String, dynamic> toJson() => {
    'name': name,
    'isDone': isDone,
  };

  factory TaskType.fromJson(Map<String, dynamic> json) {
    return TaskType(
      name: json['name'],
      isDone: json['isDone'],
    );
  }
}

class TaskList {
  final String name;
  final Color color;
  final List<TaskType>? list;

  TaskList({required this.name, required this.color ,  this.list});

  Map<String, dynamic> toJson() => {
    'name': name,
    'color': color.value, // convert Color → int
    'list': list?.map((e) => e.toJson()).toList() ?? [],
  };

  factory TaskList.fromJson(Map<String, dynamic> json) {
    return TaskList(
      name: json['name'],
      color: Color(json['color']), // int → Color
      list: (json['list'] as List)
          .map((e) => TaskType.fromJson(e))
          .toList(),
    );
  }

}


