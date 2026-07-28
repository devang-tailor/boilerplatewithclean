import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../bloc/user_bloc.dart';
import '../bloc/user_state.dart';
import '../widgets/user_tile.dart';

/// Feature entry point. Owns the [UserBloc] and kicks off the initial
/// [UserBloc.loadUsers] call.
class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserBloc>()..loadUsers(),
      child: const _UsersView(),
    );
  }
}

/// Owns the [ScrollController] that drives pagination: reaching within
/// 200px of the bottom asks the bloc for the next page. `BlocConsumer`
/// separates that (rebuild UI) from showing a snackbar on failure (`listen`).
class _UsersView extends StatefulWidget {
  const _UsersView();

  @override
  State<_UsersView> createState() => _UsersViewState();
}

class _UsersViewState extends State<_UsersView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<UserBloc>().loadMoreUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<UserBloc>();
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: AppBar(title: const Text('Users')),
      body: RefreshIndicator(
        onRefresh: bloc.loadUsers,
        child: BlocConsumer<UserBloc, UserState>(
          listenWhen: (previous, current) =>
              current.status == UserStatus.failure &&
              current.errorMessage != null,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          },
          builder: (context, state) {
            if (state.status == UserStatus.loading && state.users.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == UserStatus.failure && state.users.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(state.errorMessage ?? 'Something went wrong'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: bloc.loadUsers,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 16, top: 8),
              itemCount: state.users.length +
                  (state.status == UserStatus.loadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= state.users.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return UserTile(user: state.users[index]);
              },
            );
          },
        ),
      ),
    );
  }
}
