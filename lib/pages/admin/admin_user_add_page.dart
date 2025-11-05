import 'package:flutter/material.dart';
import 'package:product_management_application/widgets/admin/add_user_form.dart';
import 'package:product_management_application/widgets/admin/add_user_footer.dart';

class UserAddPage extends StatelessWidget {
  const UserAddPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map?;
    final isEdit = args != null;
    final controller = AddUserController();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit User' : 'Tambah User'),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(child: SingleChildScrollView(child: AddUserForm(controller: controller))),
          AddUserFooter(controller: controller, isEdit: isEdit),
        ],
      ),
    );
  }
}
