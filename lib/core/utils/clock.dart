import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Relógio do app. Os testes trocam por uma data fixa com um override,
/// para não depender do dia em que rodam (ver docs/TEST_STRATEGY.md).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
