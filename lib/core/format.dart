import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
final _date = DateFormat('d MMM y, HH.mm', 'id');

String rupiah(num value) => _rupiah.format(value);

/// `2026-12-03T10:24:00+07:00` → `3 Des 2026, 10.24`
String tanggal(DateTime? value) => value == null ? '-' : _date.format(value.toLocal());
