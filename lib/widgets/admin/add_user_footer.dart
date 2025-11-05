import 'package:flutter/material.dart';
import 'add_user_form.dart';

class AddUserFooter extends StatelessWidget {
  final AddUserController controller;
  final bool isEdit;

  const AddUserFooter({required this.controller, this.isEdit = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ValueListenableBuilder<bool>(
        valueListenable: controller.isSubmitting,
        builder: (context, isSubmitting, _) {
          return Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isSubmitting ? null : controller.cancel,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: BorderSide(color: Colors.grey.shade400),
                  ),
                  child: const Text('Batal', style: TextStyle(color: Colors.black)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: controller.canSubmit,
                  builder: (context, canSubmit, _) {
                    return ElevatedButton(
                      onPressed: (canSubmit && !isSubmitting) ? controller.submit : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: const Color(0xFFFF7A00),
                      ),
            child: isSubmitting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('Menyimpan...', style: TextStyle(color: Colors.white)),
                              ],
                            )
                          : Text(isEdit ? 'Simpan' : 'Tambah', style: const TextStyle(color: Colors.white)),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
