import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_list/logic/bloc/post_bloc.dart';
import 'package:post_list/presentation/widgets/error_state_widget.dart';
import 'package:post_list/presentation/widgets/initial_loading_widget.dart';
import 'package:post_list/presentation/widgets/loading_widget.dart';
import 'package:post_list/presentation/widgets/post_widget.dart';
import 'package:post_list/presentation/widgets/shimmer.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// Triggers data fetch when user scrolls to bottom 90% of list.
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    if (currentScroll >= (maxScroll * 0.9)) {
      context.read<PostBloc>().add(LoadNextMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Posts")),
      body: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          // 1. Initial Load / Shimmer
          if (state is PostInitial || state is PostLoading) {
            return const ShimmerLoadingWidget();
            // return const InitialLoadingWidget();
          }

          // 2. Error Handling with Retry
          if (state is ErrorState) {
            return ErrorStateWidget(
              onRetry: () => context.read<PostBloc>().add(LoadInitialPost()),
              message: state.message,
            );
          }

          // 3. Success State (Paginated List)
          if (state is PostLoaded) {
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<PostBloc>().add(RefreshPost()),
              child: ListView.builder(
                controller: _scrollController,
                // Add +1 for the bottom loader if more pages exist
                itemCount: state.hasMore
                    ? state.posts.length + 1
                    : state.posts.length,

                itemBuilder: (context, index) {
                  // show loading widget
                  if (index >= state.posts.length) {
                    return const LoadingWidget();
                  }

                  // Render Post Item
                  return PostWidget(post: state.posts[index]);
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
