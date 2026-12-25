import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/card_order_local_datasource.dart';
import '../../domain/entities/card_entity.dart';

class CardOrderNotifier extends Notifier<List<int>> {
  static const _dataSource = CardOrderLocalDataSource();

  @override
  List<int> build() {
    _load();
    return const <int>[];
  }

  Future<void> _load() async {
    final saved = await _dataSource.loadOrder();
    if (!ref.mounted) return;
    if (state.isEmpty && saved.isNotEmpty) {
      state = saved;
    }
  }

  Future<void> setOrder(List<int> cardIds) async {
    final unique = <int>[];
    for (final id in cardIds) {
      if (!unique.contains(id)) unique.add(id);
    }
    state = List.unmodifiable(unique);
    await _dataSource.saveOrder(unique);
  }

  List<CardBalanceSummary> applyTo(List<CardBalanceSummary> summaries) {
    if (state.isEmpty || summaries.length < 2) return summaries;
    final rankById = <int, int>{
      for (var i = 0; i < state.length; i++) state[i]: i,
    };
    final indexed = <(int, int, CardBalanceSummary)>[
      for (var i = 0; i < summaries.length; i++)
        (rankById[summaries[i].card.id] ?? (state.length + i), i, summaries[i]),
    ];
    indexed.sort((a, b) {
      final byRank = a.$1.compareTo(b.$1);
      if (byRank != 0) return byRank;
      return a.$2.compareTo(b.$2);
    });
    return indexed.map((entry) => entry.$3).toList(growable: false);
  }
}

final cardOrderProvider = NotifierProvider<CardOrderNotifier, List<int>>(
  CardOrderNotifier.new,
);
