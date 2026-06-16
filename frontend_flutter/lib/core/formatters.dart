import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

String formatCurrency(num value) => currencyFormat.format(value);

String formatDate(DateTime date) => dateFormat.format(date);

String statusLabel(String status) {
  switch (status) {
    case 'PENDENTE':
      return 'Pendente';
    case 'APROVADO':
      return 'Aprovado';
    case 'REJEITADO':
      return 'Rejeitado';
    default:
      return status;
  }
}

Color statusColor(String status) {
  switch (status) {
    case 'PENDENTE':
      return Colors.orange;
    case 'APROVADO':
      return Colors.green;
    case 'REJEITADO':
      return Colors.red;
    default:
      return Colors.grey;
  }
}
