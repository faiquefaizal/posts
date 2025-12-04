import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:post_list/data/models/post_model.dart';
import 'package:post_list/data/repositories/posts_repository.dart';

part 'post_event.dart';
part 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final PostsRepository post;
  PostBloc(this.post) : super(PostInitial()) {
    on<LoadIntialPost>(_intialPost);
    on<RefreshPost>(_refreshPost);
    on<LoadNextMore>(_loadNext);
  }
  void _intialPost(LoadIntialPost event, Emitter<PostState> emit) async {
    try {
      emit(PostLoading());
      final posts = await post.fetchPost(1);
      final hasMore = posts.length == 20;
      emit(PostLoaded(posts, 1, hasMore));
    } catch (e) {
      emit(ErrorState("Failed to load posts: ${e.toString()}"));
    }
  }

  void _refreshPost(RefreshPost event, Emitter<PostState> emit) {
    emit(PostLoading());
    _intialPost(LoadIntialPost(), emit);
  }

  void _loadNext(LoadNextMore event, Emitter<PostState> emit) async {
    final preState = state as PostLoaded;

    if (preState.hasMore == false) {
      return;
    }
    try {
      final nextPage = preState.currentPage + 1;

      final newPosts = await post.fetchPost(nextPage);

      emit(
        PostLoaded(
          [...preState.posts, ...newPosts],
          nextPage,
          newPosts.length == 20,
        ),
      );
    } catch (e) {
      emit(ErrorState("Failed to load more posts: ${e.toString()}"));
    }
  }
}
