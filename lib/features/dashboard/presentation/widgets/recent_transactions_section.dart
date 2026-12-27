import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/widgets/transaction_list_tile.dart';
import '../../../transactions/presentation/widgets/transaction_peek_dialog.dart';

class RecentTransactionsSection extends ConsumerWidget {
  const RecentTransactionsSection({
    super.key,
    required this.transactions,
    required this.onSeeAll,
    required this.onTapTransaction,
    required this.onDeleteTransaction,
    this.compact = false,
    this.hideAmount = false,
  });

  final List<TransactionEntity> transactions;
  final VoidCallback onSeeAll;
  final ValueChanged<TransactionEntity> onTapTransaction;
  final ValueChanged<TransactionEntity> onDeleteTransaction;
  final bool compact;
  final bool hideAmount;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _formatDateLabel(DateTime date, AppStrings s) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return s.today;
    if (target == yesterday) return s.yesterday;
    return DateFormat('d MMM yyyy', s.language.localeCode).format(date);
  }

  static List<TransactionEntity> _collapseTransferPairs(
    List<TransactionEntity> items,
  ) {
    final preferredByGroup = <String, TransactionEntity>{};
    for (final tx in items) {
      final groupId = tx.transferGroupId;
      if (groupId == null || groupId.isEmpty) continue;
      final current = preferredByGroup[groupId];
      if (current == null ||
          (current.type != TransactionKind.expense &&
              tx.type == TransactionKind.expense)) {
        preferredByGroup[groupId] = tx;
      }
    }

    final seenGroups = <String>{};
    final result = <TransactionEntity>[];
    for (final tx in items) {
      final groupId = tx.transferGroupId;
      if (groupId == null || groupId.isEmpty) {
        result.add(tx);
        continue;
      }
      if (seenGroups.add(groupId)) {
        result.add(preferredByGroup[groupId]!);
      }
    }
    return result;
  }

  static List<List<TransactionEntity>> _groupByDay(
    List<TransactionEntity> items,
  ) {
    final groups = <List<TransactionEntity>>[];
    for (final tx in items) {
      if (groups.isEmpty ||
          !_isSameDay(groups.last.first.occurredAt, tx.occurredAt)) {
        groups.add(<TransactionEntity>[tx]);
      } else {
        groups.last.add(tx);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final s = AppStrings.of(
      ref.watch(userProfileProvider.select((p) => p.language)),
    );
    final reduceMotion = ref.watch(
      userProfileProvider.select((p) => p.reduceMotion),
    );
    final groups = _groupByDay(_collapseTransferPairs(transactions));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 14, 0),
          child: Row(
            children: [
              Text(
                s.homeRecentTransactions,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              MihuuButton(
                label: s.homeSeeAll,
                trailingIcon: LucideIcons.chevronRight,
                variant: MihuuButtonVariant.ghost,
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                onPressed: onSeeAll,
              ),
            ],
          ),
        ),
        SizedBox(
          height: ds.mascotCharacter != MihuuMascotCharacter.none ? 30 : 6,
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            MihuuSurfaceCard(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var g = 0; g < groups.length; g++) ...[
                    if (g > 0)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: ds.cardBorder.withValues(alpha: 0.35),
                        ),
                      ),
                    _DateDividerRow(
                      dateLabel:
                          _formatDateLabel(groups[g].first.occurredAt, s),
                      transactions: groups[g],
                      hideAmount: hideAmount,
                      isFirst: g == 0,
                    ),
                    for (var i = 0; i < groups[g].length; i++) ...[
                      TransactionListTile(
                        transaction: groups[g][i],
                        onTap: () => onTapTransaction(groups[g][i]),
                        onDelete: () => onDeleteTransaction(groups[g][i]),
                        onLongPress: () => showTransactionPeekDialog(
                          context,
                          transaction: groups[g][i],
                          hideAmount: hideAmount,
                          onEdit: () => onTapTransaction(groups[g][i]),
                        ),
                        onPreview: () => showTransactionPeekDialog(
                          context,
                          transaction: groups[g][i],
                          hideAmount: hideAmount,
                          onEdit: () => onTapTransaction(groups[g][i]),
                        ),
                        embedded: true,
                        compact: compact,
                        hideAmount: hideAmount,
                      ),
                      if (i < groups[g].length - 1)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 72,
                          endIndent: 16,
                          color: ds.cardBorder.withValues(alpha: 0.42),
                        ),
                    ],
                  ],
                ],
              ),
            ),
            if (ds.mascotCharacter != MihuuMascotCharacter.none)
              Positioned(
                top: -23,
                left: 34,
                right: 34,
                child: LayoutBuilder(
                  builder: (context, constraints) => _WalkingTransactionMascot(
                    character: ds.mascotCharacter,
                    trackWidth: constraints.maxWidth,
                    reduceMotion: reduceMotion,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DateDividerRow extends StatelessWidget {
  const _DateDividerRow({
    required this.dateLabel,
    required this.transactions,
    required this.hideAmount,
    required this.isFirst,
  });

  final String dateLabel;
  final List<TransactionEntity> transactions;
  final bool hideAmount;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    var net = 0;
    for (final tx in transactions) {
      net += tx.type == TransactionKind.income ? tx.amount : -tx.amount;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16, isFirst ? 10 : 12, 16, 4),
      child: Row(
        children: [
          Text(
            dateLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          if (!hideAmount && net != 0)
            Text(
              CurrencyFormatter.formatSigned(
                net.abs(),
                isIncome: net > 0,
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: (net > 0 ? ds.incomeColor : ds.expenseColor)
                    .withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}

enum _StopBehavior { breathe, blink, lookAround, happy }

class _WalkingTransactionMascot extends StatefulWidget {
  const _WalkingTransactionMascot({
    required this.character,
    required this.trackWidth,
    this.reduceMotion = false,
  });

  final MihuuMascotCharacter character;
  final double trackWidth;
  final bool reduceMotion;

  @override
  State<_WalkingTransactionMascot> createState() =>
      _WalkingTransactionMascotState();
}

class _WalkingTransactionMascotState extends State<_WalkingTransactionMascot>
    with TickerProviderStateMixin {
  static const double _mascotSize = 36;
  static const double _avgSpeedPxPerSec = 30.0;
  static const double _pxPerHalfStride = 11.0;

  final _rng = math.Random();
  late final AnimationController _walkController;
  late final AnimationController _stopAnimController;
  Timer? _stopTimer;

  double _currentX = 0.0;
  double _segmentStartX = 0.0;
  double _segmentEndX = 0.0;
  double _direction = 1.0;
  double _distanceTraveled = 0.0;
  double _lastSegmentX = 0.0;
  int _stopsUntilTurn = 2;
  bool _initialized = false;
  bool _isWalking = false;
  bool _willTurnNext = false;
  _StopBehavior _lastStopBehavior = _StopBehavior.breathe;
  _StopBehavior _currentStopBehavior = _StopBehavior.breathe;

  double get _maxX => math.max(0.0, widget.trackWidth - _mascotSize);

  @override
  void initState() {
    super.initState();
    _direction = _rng.nextBool() ? 1.0 : -1.0;
    _stopsUntilTurn = 2 + _rng.nextInt(3);
    _walkController = AnimationController(vsync: this)
      ..addListener(_onWalkTick)
      ..addStatusListener(_onWalkStatus);
    _stopAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized && widget.trackWidth > _mascotSize) {
      _initialized = true;
      _currentX = _maxX * 0.72;
      _lastSegmentX = _currentX;
      if (!_isReducedMotion) {
        _scheduleStop(initial: true);
      }
    }
  }

  @override
  void didUpdateWidget(covariant _WalkingTransactionMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trackWidth != widget.trackWidth && widget.trackWidth > _mascotSize) {
      _currentX = _currentX.clamp(0.0, _maxX);
      _segmentStartX = _segmentStartX.clamp(0.0, _maxX);
      _segmentEndX = _segmentEndX.clamp(0.0, _maxX);
      if (!_initialized) {
        _initialized = true;
        _currentX = _maxX * 0.72;
        _lastSegmentX = _currentX;
        if (!_isReducedMotion) {
          _scheduleStop(initial: true);
        }
      }
    }
  }

  bool get _isReducedMotion =>
      widget.reduceMotion || MediaQuery.disableAnimationsOf(context);

  void _onWalkTick() {
    final eased = Curves.easeInOut.transform(_walkController.value);
    final nextX = _segmentStartX + (_segmentEndX - _segmentStartX) * eased;
    _distanceTraveled += (nextX - _lastSegmentX).abs();
    _lastSegmentX = nextX;
    _currentX = nextX;
  }

  void _onWalkStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _currentX = _segmentEndX;
      _lastSegmentX = _currentX;
      _isWalking = false;
      _stopsUntilTurn--;
      _scheduleStop();
    }
  }

  void _scheduleStop({bool initial = false}) {
    _stopTimer?.cancel();
    if (!mounted || _isReducedMotion) return;

    final hitEdge = (_direction > 0 && _currentX >= _maxX - 1.0) ||
        (_direction < 0 && _currentX <= 1.0);
    _willTurnNext = !initial && (hitEdge || _stopsUntilTurn <= 0);

    final choices = _StopBehavior.values
        .where((b) => b != _lastStopBehavior)
        .toList();
    _currentStopBehavior = choices[_rng.nextInt(choices.length)];
    _lastStopBehavior = _currentStopBehavior;

    final stopMs = 1000 + _rng.nextInt(3001);
    _stopAnimController.duration = Duration(milliseconds: stopMs);
    _stopAnimController.forward(from: 0.0);

    setState(() {});

    _stopTimer = Timer(Duration(milliseconds: stopMs), () {
      if (!mounted || _isReducedMotion) return;
      _startNextWalkSegment();
    });
  }

  void _startNextWalkSegment() {
    if (_maxX <= 1.0) {
      _scheduleStop();
      return;
    }

    if (_willTurnNext) {
      _direction = -_direction;
      _stopsUntilTurn = 2 + _rng.nextInt(3);
      _willTurnNext = false;
    }

    final frac = 0.15 + _rng.nextDouble() * 0.20;
    final desiredDistance = math.max(18.0, _maxX * frac);
    final rawTarget = _currentX + _direction * desiredDistance;
    final clampedTarget = rawTarget.clamp(0.0, _maxX);
    final actualDistance = (clampedTarget - _currentX).abs();

    if (actualDistance < 4.0) {
      _direction = -_direction;
      _stopsUntilTurn = 2 + _rng.nextInt(3);
      _scheduleStop();
      return;
    }

    _segmentStartX = _currentX;
    _segmentEndX = clampedTarget;
    _lastSegmentX = _currentX;
    _isWalking = true;

    final durationMs =
        ((actualDistance / _avgSpeedPxPerSec) * 1000).round().clamp(500, 12000);
    _walkController.duration = Duration(milliseconds: durationMs);
    _walkController.forward(from: 0.0);
  }

  MihuuMascotPetState? _buildStopPetState(double t) {
    if (_isWalking) {
      return MihuuMascotPetState(
        eyeLookOffset: Offset(_direction * 0.35, 0.0),
      );
    }

    if (_willTurnNext && t > 0.65) {
      final lookT = Curves.easeOut.transform(((t - 0.65) / 0.35).clamp(0.0, 1.0));
      return MihuuMascotPetState(
        eyeLookOffset: Offset(-_direction * 0.7 * lookT, 0.0),
      );
    }

    switch (_currentStopBehavior) {
      case _StopBehavior.breathe:
        return null;
      case _StopBehavior.blink:
        final blinkT = (t > 0.35 && t < 0.65)
            ? math.sin(((t - 0.35) / 0.30) * math.pi)
            : 0.0;
        return MihuuMascotPetState(eyeClosure: blinkT);
      case _StopBehavior.lookAround:
        final lookX = math.sin(t * math.pi * 2) * 0.75;
        return MihuuMascotPetState(eyeLookOffset: Offset(lookX, 0.0));
      case _StopBehavior.happy:
        final envelope = math.sin(t * math.pi).clamp(0.0, 1.0);
        return MihuuMascotPetState(
          eyeClosure: envelope,
          smileIntensity: envelope * 0.9,
          blushIntensity: envelope * 0.5,
        );
    }
  }

  @override
  void dispose() {
    _stopTimer?.cancel();
    _walkController.dispose();
    _stopAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = _isReducedMotion;
    final listenable = Listenable.merge([_walkController, _stopAnimController]);

    return SizedBox(
      height: _mascotSize,
      child: AnimatedBuilder(
        animation: listenable,
        builder: (context, _) {
          final walkT = _walkController.value;
          final walkIntensity = (!reduced && _isWalking)
              ? math.sin(walkT * math.pi).clamp(0.0, 1.0)
              : 0.0;
          final walkPhase = _distanceTraveled * (math.pi / _pxPerHalfStride);
          final petState =
              reduced ? null : _buildStopPetState(_stopAnimController.value);

          return Align(
            alignment: Alignment.topLeft,
            child: Transform.translate(
              offset: Offset(_currentX.clamp(0.0, _maxX), 0),
              child: MihuuAnimatedMascot(
                character: widget.character,
                pose: MihuuMascotPose.peeking,
                size: _mascotSize,
                animate: !reduced,
                showIdleTail: true,
                petState: petState,
                walkPhase: walkPhase,
                walkIntensity: walkIntensity,
                walkDirection: _direction,
              ),
            ),
          );
        },
      ),
    );
  }
}
