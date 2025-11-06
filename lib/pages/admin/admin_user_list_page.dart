import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:product_management_application/controllers/user_controller.dart';
import 'package:product_management_application/models/user_model.dart';
import 'package:product_management_application/routes/app_routes.dart';
import 'package:product_management_application/widgets/filter/widget_filter_bar_v1.dart';
import 'package:product_management_application/widgets/admin/user_item_card.dart';
import 'package:product_management_application/widgets/widget_floating_button.dart';

class AdminUserListPage extends StatefulWidget {
  const AdminUserListPage({super.key});

  @override
  State<AdminUserListPage> createState() => _AdminUserListPageState();
}

class _AdminUserListPageState extends State<AdminUserListPage> {
  List<UserModel> users = [];
  bool isLoading = true;
  bool isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  // Client-side sorting state (driven by filter bar)
  String _sortBy = 'Status'; // 'Nama' | 'Status'
  String _sortOrder = 'Asc'; // 'Asc' | 'Desc'

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _loadUsers({String name = ''}) async {
    setState(() => isLoading = true);
    try {
      final result = await UserController.getUsers(
        page: 1,
        size: 10,
        name: name,
      );
      // Apply client-side sorting based on current criteria before setting state
      final sorted = [...result];
      _sortListInPlace(sorted);
      setState(() {
        users = sorted;
      });
    } catch (e) {
      print('Error fetching users: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _startSearch() {
    setState(() {
      isSearching = true;
    });
    // focus the search field slightly after widget rebuild
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) FocusScope.of(context).requestFocus(_searchFocus);
    });
  }

  void _stopSearch() {
    setState(() {
      isSearching = false;
    });
    _searchController.clear();
    // reload the full list
    _loadUsers();
  }

  Future<void> _performSearch(String query) async {
    // call API and update users list
    await _loadUsers(name: query.trim());
  }

  int _compareBy(String a, String b) {
    final aa = a.toLowerCase();
    final bb = b.toLowerCase();
    final cmp = aa.compareTo(bb);
    return _sortOrder == 'Asc' ? cmp : -cmp;
  }

  void _sortListInPlace(List<UserModel> list) {
    list.sort((u1, u2) {
      switch (_sortBy) {
        case 'Nama':
          return _compareBy(u1.name, u2.name);
        case 'Status':
        default:
          return _compareBy(u1.status, u2.status);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: isSearching
            ? SizedBox(
                height: kToolbarHeight - 12,
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Search by name',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  onSubmitted: (value) {
                    _performSearch(value);
                  },
                ),
              )
            : const Text("Management User"),
        actions: isSearching
            ? [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: _stopSearch,
                ),
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.black),
                  onPressed: () => _performSearch(_searchController.text),
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(
                    PhosphorIconsRegular.magnifyingGlass,
                    color: Colors.black,
                  ),
                  onPressed: _startSearch,
                ),
              ],
      ),
      // Reusable floating action button for adding a new user (orange + button).
      floatingActionButton: WidgetFloatingButton(
        tooltip: 'Add user',
        backgroundColor: const Color(0xFFFF7A00),
        icon: const Icon(PhosphorIconsBold.plus, color: Colors.white, size: 28),
        onPressed: () async {
          final result = await Navigator.pushNamed(context, AppRoutes.userAdd);
          if (result == true) {
            _loadUsers(name: _searchController.text.trim());
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Column(
        children: [
          WidgetFilterBarV1(
            initialFilter: _sortBy,
            initialSortOrder: _sortOrder,
            onChanged: (filter, order) {
              setState(() {
                _sortBy = filter;
                _sortOrder = order;
                _sortListInPlace(users);
              });
            },
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadUsers,
                    child: ListView.separated(
                      itemCount: users.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 1),
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return UserItemCard(
                          name: user.name,
                          phone: user.phone,
                          email: user.email,
                          imageUrl: user.avatar,
                          status: user.status,
                          onTapMenu: () {
                            showModalBottomSheet(
                              context: context,
                              builder: (_) => Container(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.edit),
                                      title: const Text('Edit User'),
                                      onTap: () async {
                                        Navigator.pop(context);
                                        final result = await Navigator.pushNamed(
                                          context,
                                          AppRoutes.userAdd,
                                          arguments: {
                                            'isEdit': true,
                                            'user': user,
                                          },
                                        );
                                        if (result == true) {
                                          // If edit page indicates changes were saved, refresh list
                                          // (the add/edit page does Navigator.pop(true) on success)
                                          _loadUsers(name: _searchController.text.trim());
                                        }
                                      },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.delete_outline),
                                      title: const Text('Delete User'),
                                      onTap: () async {
                                        Navigator.pop(context);
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            title: const Text('Hapus Pengguna'),
                                            content: const Text('Apakah Anda yakin ingin menghapus pengguna ini?'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
                                              TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Hapus', style: TextStyle(color: Color(0xFFEB2F2F)))),
                                            ],
                                          ),
                                        );

                                        if (confirm == true) {
                                          try {
                                            await UserController.deleteUser(user.id);
                                            // refresh list
                                            _loadUsers(name: _searchController.text.trim());
                                            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengguna berhasil dihapus')));
                                          } catch (e) {
                                            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus pengguna: $e')));
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
