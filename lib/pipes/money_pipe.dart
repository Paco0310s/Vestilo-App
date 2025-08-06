class MoneyPipe {
  // Con comas despues de cada 3 digitos
  static String formatWithCommas(double amount) {
    return '\$${amount.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }
}
