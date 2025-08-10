UserRole getUserRole(String? role) {
  switch (role) {
    case 'Administrador':
      return UserRole.admin;
    case 'Vendedor':
      return UserRole.seller;
    case 'Cliente':
      return UserRole.client;
    default:
      return UserRole.none;
  }
}

enum UserRole { admin, seller, client, none }
