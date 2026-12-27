import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../repositories/user_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/card_list.dart';
import '../../widgets/chip_label.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import 'user_form_screen.dart';

/// The People tab: every profile, with chips to show one role only.
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late Stream<List<UserModel>> _users;

  /// The role to show, or null for everyone.
  UserRole? _role;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() => _users = UserRepository().watchAllUsers();

  void _retry() => setState(_listen);

  void _openForm([UserModel? user]) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => UserFormScreen(user: user)));
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'People',
      addTooltip: 'Add user',
      onAdd: () => _openForm(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _roleChips(),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _users,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ErrorView(error: snapshot.error, onRetry: _retry);
                }
                if (!snapshot.hasData) return const LoadingView();

                final users = snapshot.data!
                    .where((user) => _role == null || user.role == _role)
                    .toList();
                if (users.isEmpty) {
                  return const EmptyView(
                    icon: Icons.people_outline,
                    title: 'Nobody here yet',
                    message:
                        'Tap + to add a person. Create their login in the '
                        'Firebase console first.',
                  );
                }
                return CardList(
                  itemCount: users.length,
                  itemBuilder: (context, index) => _userCard(users[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.m,
        AppSpacing.m,
        0,
      ),
      child: Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.xs,
        children: [
          // null stands for "All".
          for (final role in [null, ...UserRole.values])
            ChoiceChip(
              label: Text(role == null ? 'All' : '${role.label}s'),
              selected: _role == role,
              onSelected: (_) => setState(() => _role = role),
            ),
        ],
      ),
    );
  }

  Widget _userCard(UserModel user) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.person_outline),
        title: Text(user.fullName),
        subtitle: Text(
          user.universityId.isEmpty ? user.email : user.universityId,
        ),
        trailing: ChipLabel(label: user.role.label),
        onTap: () => _openForm(user),
      ),
    );
  }
}
