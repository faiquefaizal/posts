import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_list/logic/bloc/post_bloc.dart';
import 'package:post_list/presentation/widgets/error_state_widget.dart';
import 'package:post_list/presentation/widgets/initial_loading_widget.dart';
import 'package:post_list/presentation/widgets/loading_widget.dart';
import 'package:post_list/presentation/widgets/post_widget.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    // TODO: implement initState
    _scrollController.addListener(_onScroll);
    super.initState();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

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
      appBar: AppBar(title: Text("Posts")),
      body: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          if (state is PostInitial || state is LoadingWidget) {
            return InitialLoadingWidget();
          }
          if (state is ErrorState) {
            return ErrorStateWidget(
              onRetry: () {
                context.read<PostBloc>().add(LoadIntialPost());
              },
              message: state.message,
            );
          }
          if (state is PostLoaded) {
            return RefreshIndicator(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: state.hasMore
                    ? state.posts.length + 1
                    : state.posts.length,
                itemBuilder: (context, index) {
                  if (index >= state.posts.length) {
                    return LoadingWidget();
                  }
                  final post = state.posts[index];
                  return PostWidget(post: post);
                },
              ),
              onRefresh: () async {
                context.read<PostBloc>().add(RefreshPost());
              },
            );
          }
          return SizedBox.shrink();
        },
      ),
    );
  }
}
