import 'package:flutter/material.dart';

import '../models/user_account.dart';

class RolePermissionsCard extends StatelessWidget {
  final UserRole role;

  const RolePermissionsCard({
    super.key,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hak Akses ${role.displayName}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ...role.permissions.map(
              (permission) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(permission)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
