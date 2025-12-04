import 'package:equatable/equatable.dart';

class PostModel extends Equatable {
  final String id;
  final String title;
  final String body;
  const PostModel({required this.id, required this.title, required this.body});
  factory PostModel.fromJson(Map<String, dynamic> map) {
    return PostModel(
      id: map["id"].toString(),
      title: map["title"].toString(),
      body: map["body"].toString(),
    );
  }

  @override
  List<Object> get props => [id];
}
