enum AppRole { admin, seller, customer }

extension AppRoleX on AppRole {
  String get label => switch (this) {
        AppRole.admin => 'Admin',
        AppRole.seller => 'Seller',
        AppRole.customer => 'Customer',
      };

  static AppRole? tryParse(String? raw) {
    if (raw == null) return null;
    return switch (raw.toLowerCase()) {
      'admin' => AppRole.admin,
      'seller' => AppRole.seller,
      'customer' => AppRole.customer,
      _ => null,
    };
  }
}

