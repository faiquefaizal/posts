import 'package:equatable/equatable.dart';

class PostModel extends Equatable {
  final String id;
  final String title;
  final String body;
  const PostModel({required this.id, required this.title, required this.body});
  factory PostModel.fromJson(Map<String, String> map) {
    return PostModel(id: map["id"]!, body: map["body"]!, title: map["title"]!);
  }

  @override
  List<Object> get props => [id];
}
