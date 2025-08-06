class Validations {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'El correo electrónico no puede estar vacío';
    }
    if (!EmailValidator.validate(value)) {
      return 'Correo electrónico no válido';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña no puede estar vacía';
    }
    if (value.length < 8) {
      return 'La contraseña debe tener al menos 8 caracteres';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'El nombre no puede estar vacío';
    }
    if (value.length < 3) {
      return 'El nombre debe tener al menos 3 caracteres';
    }
    return null;
  }

  static String? validateLastName(String? value) {
    if (value == null || value.isEmpty) {
      return 'El apellido no puede estar vacío';
    }
    if (value.length < 3) {
      return 'El apellido debe tener al menos 3 caracteres';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'El teléfono no puede estar vacío';
    }
    if (!PhoneValidator.validate(value)) {
      return 'El teléfono debe tener 10 dígitos';
    }

    return null;
  }

  static String? validateConfirmPassword(String? value, String text) {
    if (value == null || value.isEmpty) {
      return 'La confirmación de la contraseña no puede estar vacía';
    }
    if (value != text) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  static String? validateAccountName(String? value) {
    if (value == null || value.isEmpty) {
      return 'El nombre de la cuenta no puede estar vacío';
    }
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'El saldo no puede estar vacío';
    }
    final double? amount = double.tryParse(value);
    if (amount == null || amount < 0) {
      return 'El saldo debe ser un número positivo';
    }
    return null;
  }

  static String? validateCardNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'El número de tarjeta no puede estar vacío';
    }
    // Remover espacios y caracteres no numéricos
    final cleanNumber = value.replaceAll(RegExp(r'\D'), '');
    if (cleanNumber.length < 13 || cleanNumber.length > 19) {
      return 'El número de tarjeta debe tener entre 13 y 19 dígitos';
    }
    return null;
  }

  static String? validateExpirationDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'La fecha de expiración no puede estar vacía';
    }
    // Formato esperado: MM/YY o MM/YYYY
    final RegExp expDateRegExp = RegExp(r'^(0[1-9]|1[0-2])\/(\d{2}|\d{4})$');
    if (!expDateRegExp.hasMatch(value)) {
      return 'Formato inválido. Use MM/YY';
    }

    final parts = value.split('/');
    final month = int.parse(parts[0]);
    final year = int.parse(parts[1]);
    final currentYear = DateTime.now().year % 100; // Últimos 2 dígitos del año actual
    final currentMonth = DateTime.now().month;

    // Si el año es de 2 dígitos, convertir a 4 dígitos
    final fullYear = year < 100 ? 2000 + year : year;
    final shortYear = fullYear % 100;

    // Verificar que la fecha no haya expirado
    if (shortYear < currentYear || (shortYear == currentYear && month < currentMonth)) {
      return 'La tarjeta ha expirado';
    }

    return null;
  }

  static String? validateCVV(String? value) {
    if (value == null || value.isEmpty) {
      return 'El CVV no puede estar vacío';
    }
    if (value.length < 3 || value.length > 4) {
      return 'El CVV debe tener 3 o 4 dígitos';
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'El CVV solo puede contener números';
    }
    return null;
  }

  static String? validateCardHolder(String? value) {
    if (value == null || value.isEmpty) {
      return 'El nombre del titular no puede estar vacío';
    }
    if (value.length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }
    return null;
  }
}

class EmailValidator {
  static final RegExp _emailRegExp = RegExp(r'^[a-zA-Z0-9_.]+@[a-zA-Z0-9]+\.[a-zA-Z]+');

  static bool validate(String email) {
    return _emailRegExp.hasMatch(email);
  }
}

class PhoneValidator {
  static final RegExp _phoneRegExp = RegExp(r'^[0-9]{10}$');

  static bool validate(String phone) {
    return _phoneRegExp.hasMatch(phone);
  }
}

class NameValidator {
  static final RegExp _nameRegExp = RegExp(r'^[a-zA-Z]{3,}$');

  static bool validate(String name) {
    return _nameRegExp.hasMatch(name);
  }
}
