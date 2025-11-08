import 'package:flutter/material.dart';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:product_management_application/widgets/form/input_field.dart';
import 'package:image_picker/image_picker.dart';
import 'package:product_management_application/controllers/auth_controller.dart';
import 'package:product_management_application/controllers/user_controller.dart';
import 'package:product_management_application/models/user_model.dart';
import 'package:product_management_application/utils/image_utils.dart';
import 'package:product_management_application/widgets/admin/upload_image_section.dart';

/// Controller used to coordinate the form and an external footer/button row.
class AddUserController {
  AddUserController();

  /// Notifies when the form is submitting
  final ValueNotifier<bool> isSubmitting = ValueNotifier<bool>(false);

  /// Notifies whether the form can be submitted
  final ValueNotifier<bool> canSubmit = ValueNotifier<bool>(false);

  /// Assigned by the form to perform submit action
  void Function()? submit;

  /// Assigned by the form to perform cancel action
  void Function()? cancel;
}

class AddUserForm extends StatefulWidget {
  /// Optional controller shared with a footer or parent page.
  final AddUserController? controller;

  const AddUserForm({this.controller, super.key});

  @override
  State<AddUserForm> createState() => _AddUserFormState();
}

class _AddUserFormState extends State<AddUserForm> {
  late final AddUserController _controller;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool isActive = false;
  bool _obscure = true;
  bool _isSubmitting = false;
  XFile? _pickedImage;
  final ImagePicker _picker = ImagePicker();
  List<String> _roles = ['user'];
  bool _isEdit = false;
  UserModel? _existingUser;
  bool _didInitFromArgs = false;

  // avatar URL builder is now global: use buildImageUrl from utils

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AddUserController();
    _nameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);
    // wire controller callbacks
    _controller.submit = _onSubmit;
    _controller.cancel = _onCancel;
    // initial notifier values
    _controller.canSubmit.value = _canSubmit;
    _controller.isSubmitting.value = _isSubmitting;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitFromArgs) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _isEdit = (args['isEdit'] == true);
      final passedUser = args['user'];
      if (passedUser is UserModel) {
        _existingUser = passedUser;
        _nameController.text = passedUser.name;
        _emailController.text = passedUser.email;
        _phoneController.text = passedUser.phone;
        final st = (passedUser.status).toString().toLowerCase();
        isActive = st == 'active' || st == 'aktif' || st == 'on' || st == '1';
        if (passedUser.roles.isNotEmpty) {
          _roles = passedUser.roles.map((e) => e.toLowerCase()).toList();
        }
      }
    }
    _didInitFromArgs = true;
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
    // propagate canSubmit to external listeners
    _controller.canSubmit.value = _canSubmit;
  }

  bool get _canSubmit {
    final nameValid = _nameController.text.trim().isNotEmpty;
    final emailValid = _emailController.text.trim().isNotEmpty;
    if (_isEdit) {
      return nameValid && emailValid;
    }
    final passwordValid = _passwordController.text.trim().isNotEmpty;
    return nameValid && emailValid && passwordValid;
  }

  void _onUploadImage() {
    _pickImage();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 80);
      if (file != null) {
        setState(() {
          _pickedImage = file;
        });
        // Re-broadcast state to footer buttons (if any)
        _controller.canSubmit.value = _canSubmit;
      }
    } catch (e) {
      print('Image pick error: $e');
    }
  }

  void _onCancel() {
    Navigator.of(context).pop();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isEdit) {
      _updateUser();
      return;
    }
    _submitToApi();
  }

  Future<void> _updateUser() async {
    if (_existingUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data user tidak tersedia')),
      );
      return;
    }
  setState(() => _isSubmitting = true);
  _controller.isSubmitting.value = true;
    try {
      await UserController.updateUser(
        userId: _existingUser!.id,
        name: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        status: isActive ? 'active' : 'inactive',
        roles: _roles,
      );

      if (_pickedImage != null) {
        final userId = _existingUser!.id;
        if (userId.isNotEmpty) {
          await UserController.uploadAvatar(userId: userId, file: _pickedImage!);
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User berhasil diperbarui')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
      _controller.isSubmitting.value = false;
    }
  }

  Future<void> _submitToApi() async {
    setState(() => _isSubmitting = true);
    _controller.isSubmitting.value = true;
    try {
      final auth = AuthController();
      final res = await auth.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        password: _passwordController.text,
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        status: isActive ? 'active' : 'inactive',
        roles: _roles,
      );
      if (_pickedImage != null) {
        final userId = _extractUserIdFromResponse(res);
        if (userId != null && userId.isNotEmpty) {
          await UserController.uploadAvatar(userId: userId, file: _pickedImage!);
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User berhasil didaftarkan')));
      Navigator.of(context).pop(true);
    } catch (e) {
      final msg = e.toString();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Register error: $msg')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
      _controller.isSubmitting.value = false;
    }
  }

  String? _extractUserIdFromResponse(Map<String, dynamic> res) {
    try {
      if (res.containsKey('user_id')) return res['user_id']?.toString();
      if (res.containsKey('data')) {
        final data = res['data'];
        if (data is Map && data.containsKey('user_id')) {
          return data['user_id']?.toString();
        }
      }
    } catch (_) {}
    return null;
  }

  void _showRolesPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final Set<String> temp = _roles.toSet();
        return StatefulBuilder(builder: (context, setModalState) {
          void toggleRole(String role) {
            if (temp.contains(role)) {
              if (temp.length == 1) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih minimal satu role')));
                return;
              }
              temp.remove(role);
            } else {
              temp.add(role);
            }
            setModalState(() {});
          }

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('Roles', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                CheckboxListTile(
                  value: temp.contains('user'),
                  title: const Text('User'),
                  onChanged: (_) => toggleRole('user'),
                ),
                CheckboxListTile(
                  value: temp.contains('admin'),
                  title: const Text('Admin'),
                  onChanged: (_) => toggleRole('admin'),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _roles = temp.map((e) => e.toLowerCase()).toList();
                        });
                        // Pastikan tombol footer ikut ter-update
                        _controller.canSubmit.value = _canSubmit;
                        Navigator.of(context).pop();
                      },
                      child: const Text('Simpan'),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        });
      },
    ).whenComplete(() {
      // Saat sheet ditutup lewat Simpan/Batal/tap luar, rebroadcast canSubmit
      if (mounted) {
        _controller.canSubmit.value = _canSubmit;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? 'Edit User' : 'Tambah User',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Masukkan detail user untuk menambahkannya ke management user',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),

            // Shared upload image section (user uses displayAsWidget=true so
            // the widget uses Image.file/Image.network for rendering)
            UploadImageSection(
              file: _pickedImage != null ? File(_pickedImage!.path) : null,
              networkImageUrl: _existingUser != null && _existingUser!.avatar.isNotEmpty
                  ? buildImageUrl(_existingUser!.avatar)
                  : null,
              onPickImage: _onUploadImage,
              displayAsWidget: true,
            ),

            const SizedBox(height: 12),
            InputField(
              label: 'Nama User*',
              hint: 'Masukan nama user',
              controller: _nameController,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nama harus diisi';
                }
                return null;
              },
              suffix: Icon(Icons.person),
              enabled: !_isSubmitting,
            ),
            const SizedBox(height: 12),
            InputField(
              label: 'No Telepon',
              hint: 'Masukan no telepon',
              controller: _phoneController,
              keyboardType: TextInputType.number,
              suffix: Icon(Icons.phone),
              enabled: !_isSubmitting,
            ),
            const SizedBox(height: 12),

            InputField(
              label: 'Email*',
              hint: 'Masukan email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Email harus diisi';
                }
                if (!RegExp(
                  r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}",
                ).hasMatch(v.trim())) {
                  return 'Email tidak valid';
                }
                return null;
              },
              suffix: Icon(Icons.email),
              enabled: !_isSubmitting,
            ),

            const SizedBox(height: 12),
            if (!_isEdit)
              InputField(
                label: 'Password*',
                hint: 'Masukan password',
                controller: _passwordController,
                obscureText: _obscure,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Password harus diisi';
                  } else if (v.trim().length < 6) {
                    return 'Password minimal 6 karakter';
                  }
                  return null;
                },
                suffix: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
                  splashRadius: 18,
                  iconSize: 20,
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                enabled: !_isSubmitting,
              ),

            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Roles', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _isSubmitting ? null : _showRolesPicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _roles.map((r) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(r[0].toUpperCase() + r.substring(1)),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.close, size: 16, color: Colors.grey),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Status User',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Jika user telah lama tidak aktif anda bisa menonaktifkan status user secara manual',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: isActive,
                    onChanged: (v) {
                      setState(() => isActive = v);
                      // Tidak memengaruhi validasi, tapi tetap broadcast untuk konsistensi
                      _controller.canSubmit.value = _canSubmit;
                    },
                    activeThumbColor: const Color(0xFFFF7A00),
                    inactiveThumbColor: const Color(0xFFB0B0B0),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
