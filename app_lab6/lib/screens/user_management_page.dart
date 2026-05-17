import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/user_api_service.dart';

const _roles = ['Admin', 'User', 'Manager'];

String get _defaultBaseUrl {
  if (!kIsWeb && Platform.isAndroid) {
    return 'http://127.0.0.1:7154';
  }
  return 'http://127.0.0.1:7154';
}

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key, this.autoLoad = true});

  final bool autoLoad;

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final _formKey = GlobalKey<FormState>();
  final _baseUrlController = TextEditingController(text: _defaultBaseUrl);
  final _searchController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  List<AppUser> _users = [];
  AppUser? _selectedUser;
  String _role = _roles.first;
  bool _loading = false;

  UserApiService get _service =>
      UserApiService(baseUrl: _baseUrlController.text);

  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadUsers());
    }
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
    } on Object catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadUsers() {
    return _run(() async {
      final users = await _service.fetchUsers();
      setState(() => _users = users);
    });
  }

  Future<void> _findUser() {
    final id = int.tryParse(_searchController.text.trim());
    if (id == null) {
      _showMessage('Enter a valid user id.');
      return Future.value();
    }

    return _run(() async {
      final user = await _service.fetchUser(id);
      setState(() {
        _users = [user];
        _selectUser(user);
      });
    });
  }

  Future<void> _saveUser() {
    if (!_formKey.currentState!.validate()) {
      return Future.value();
    }

    final user = AppUser(
      id: _selectedUser?.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      role: _role,
    );

    return _run(() async {
      if (user.id == null) {
        await _service.createUser(user);
        _showMessage('User created.');
      } else {
        await _service.updateUser(user);
        _showMessage('User updated.');
      }

      _clearForm();
      await _loadUsers();
    });
  }

  Future<void> _deleteUser(AppUser user) {
    final id = user.id;
    if (id == null) {
      _showMessage('This user does not have an id.');
      return Future.value();
    }

    return _run(() async {
      await _service.deleteUser(id);
      if (_selectedUser?.id == id) {
        _clearForm();
      }
      _showMessage('User deleted.');
      await _loadUsers();
    });
  }

  void _selectUser(AppUser user) {
    _selectedUser = user;
    _nameController.text = user.name;
    _emailController.text = user.email;
    _passwordController.text = user.password;
    _role = _roles.contains(user.role) ? user.role : _roles.first;
  }

  void _clearForm() {
    setState(() {
      _selectedUser = null;
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _role = _roles.first;
    });
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 6 - User API'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadUsers,
            tooltip: 'Refresh users',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;

              return Padding(
                padding: const EdgeInsets.all(16),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 360, child: _buildEditor()),
                          const SizedBox(width: 16),
                          Expanded(child: _buildUserList()),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(child: _buildEditor()),
                          const SizedBox(height: 16),
                          Expanded(child: _buildUserList()),
                        ],
                      ),
              );
            },
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 3),
        ],
      ),
    );
  }

  Widget _buildEditor() {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _selectedUser == null ? 'Create user' : 'Edit user',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _baseUrlController,
              decoration: const InputDecoration(
                labelText: 'ASP.NET Core API base URL',
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Search by ID',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _loading ? null : _findUser,
                  child: const Text('Find'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Name is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) {
                  return 'Email is required';
                }
                if (!email.contains('@')) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
              validator: (value) => value == null || value.length < 4
                  ? 'Password must be at least 4 characters'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey(_role),
              initialValue: _role,
              decoration: const InputDecoration(
                labelText: 'Role',
                prefixIcon: Icon(Icons.admin_panel_settings),
              ),
              items: _roles
                  .map(
                    (role) => DropdownMenuItem(value: role, child: Text(role)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _role = value);
                }
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _saveUser,
              icon: Icon(_selectedUser == null ? Icons.add : Icons.save),
              label: Text(_selectedUser == null ? 'Create' : 'Update'),
            ),
            TextButton.icon(
              onPressed: _loading ? null : _clearForm,
              icon: const Icon(Icons.clear),
              label: const Text('Clear'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList() {
    if (_users.isEmpty && !_loading) {
      return const Center(child: Text('No users loaded.'));
    }

    return ListView.separated(
      itemCount: _users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final user = _users[index];
        final selected = user.id != null && user.id == _selectedUser?.id;
        final roleLetter = user.role.isEmpty ? '?' : user.role.characters.first;

        return Card(
          elevation: selected ? 2 : 0,
          child: ListTile(
            selected: selected,
            leading: CircleAvatar(child: Text(roleLetter)),
            title: Text(user.name.isEmpty ? 'Unnamed user' : user.name),
            subtitle: Text(
              'ID: ${user.id ?? '-'} | ${user.email} | Role: ${user.role}',
            ),
            onTap: () => setState(() => _selectUser(user)),
            trailing: IconButton(
              onPressed: _loading ? null : () => _deleteUser(user),
              tooltip: 'Delete user',
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        );
      },
    );
  }
}
