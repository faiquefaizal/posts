part of 'post_bloc.dart';

@immutable
sealed class PostEvent {}

final class LoadInitialPost extends PostEvent {}

final class LoadNextMore extends PostEvent {}

final class RefreshPost extends PostEvent {}
