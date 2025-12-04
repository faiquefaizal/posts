import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:post_list/data/models/post_model.dart';
import 'package:post_list/data/repositories/posts_repository.dart';

part 'post_event.dart';
part 'post_state.dart';

/// Manages the business logic for the Post List feature.
///
/// This Bloc handles three main operations:
/// 1. [LoadInitialPost]: Fetches the first page of data.
/// 2. [RefreshPost]: Resets the list and re-fetches data.
/// 3. [LoadNextMore]: Handles infinite scrolling by appending new data.
class PostBloc extends Bloc<PostEvent, PostState> {
  final PostsRepository post;

  PostBloc(this.post) : super(PostInitial()) {
    // Register event handlers
    on<LoadInitialPost>(_intialPost);
    on<RefreshPost>(_refreshPost);
    on<LoadNextMore>(_loadNext);
  }

  /// Handler for fetching the initial batch of posts (Page 1).
  ///
  /// This triggers a full UI reset by emitting [PostLoading] before fetching.
  Future<void> _intialPost(
    LoadInitialPost event,
    Emitter<PostState> emit,
  ) async {
    try {
      // 1. Transition to loading state to show spinner
      emit(PostLoading());

      // 2. Fetch data from repository (Page 1 default)
      final posts = await post.fetchPost(1);

      // 3. Determine if more pages exist (Limit is hardcoded to 20)
      final hasMore = posts.length == 20;

      // 4. Emit successful load
      emit(PostLoaded(posts, 1, hasMore));
    } catch (e) {
      log(e.toString());
      // 5. Handle network or parsing errors
      emit(ErrorState("Failed to load posts: ${e.toString()}"));
    }
  }

  /// Handler for Pull-to-Refresh actions.
  ///
  /// Reuses the [_intialPost] logic to clear the current list and
  /// fetch fresh data from the server.
  void _refreshPost(RefreshPost event, Emitter<PostState> emit) async {
    await _intialPost(LoadInitialPost(), emit);
  }

  /// Handler for Infinite Scrolling (Pagination).
  ///
  /// Appends new posts to the existing list without blocking the UI.
  void _loadNext(LoadNextMore event, Emitter<PostState> emit) async {
    // Assumption: This event is only added when state is already PostLoaded.
    final preState = state as PostLoaded;

    // Optimization: Stop execution if we already know there is no more data.
    if (preState.hasMore == false) {
      return;
    }
    try {
      // Calculate next page index based on current state
      final nextPage = preState.currentPage + 1;

      final newPosts = await post.fetchPost(nextPage);

      // State Update:
      // Merge the old posts with the new posts using the spread operator (...)
      // to maintain immutability.
      emit(
        PostLoaded(
          [...preState.posts, ...newPosts],
          nextPage,
          newPosts.length == 20, // Update hasMore flag for the next cycle
        ),
      );
    } catch (e) {
      emit(ErrorState("Failed to load more posts: ${e.toString()}"));
    }
  }
}
