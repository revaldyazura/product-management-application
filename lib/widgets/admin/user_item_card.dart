import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class UserItemCard extends StatelessWidget {
  final String name;
  final String phone;
  final String email;
  final String imageUrl;
  final String status;
  final VoidCallback? onTapMenu;

  const UserItemCard({
    super.key,
    required this.name,
    required this.phone,
    required this.email,
    required this.imageUrl,
    required this.status,
    this.onTapMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE6E9EF), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: ShapeDecoration(
              image: DecorationImage(
                image: imageUrl.isNotEmpty
                          ? NetworkImage('http://10.0.2.2:8000$imageUrl')
                          : const AssetImage('assets/images/default-avatar.svg')
                                as ImageProvider,
                fit: BoxFit.cover,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Color(0xFF050506),
                        fontSize: 14,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (status == 'active')
                      const Icon(
                        PhosphorIconsFill.checkCircle,
                        size: 16,
                        color: Color.fromARGB(255, 39, 183, 29),
                      )
                    else if (status == 'inactive')
                      const Icon(
                        PhosphorIconsFill.warningCircle,
                        size: 16,
                        color: Color(0xFFFFA800),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      phone,
                      style: const TextStyle(
                        color: Color(0xFF5B5C63),
                        fontSize: 12,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const ShapeDecoration(
                        color: Color(0xFFD9D9D9),
                        shape: OvalBorder(),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      email,
                      style: const TextStyle(
                        color: Color(0xFF5B5C63),
                        fontSize: 12,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: onTapMenu,
            child: const Icon(
              Icons.more_vert_rounded,
              color: Color(0xFF5B5C63),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
