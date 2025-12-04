part of 'post_bloc.dart';

@immutable
sealed class PostState {}

final class PostInitial extends PostState {}

final class PostLoading extends PostState {}

final class PostLoaded extends PostState {
  final List<PostModel> posts;
  final bool hasMore;
  final int currentPage;
  PostLoaded(this.posts, this.currentPage, [this.hasMore = true]);
}

final class ErrorState extends PostState {
  final String message;
  ErrorState(this.message);
}
