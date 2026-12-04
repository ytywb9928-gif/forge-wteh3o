import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TasbeehView extends StatefulWidget {
  final SharedPreferences prefs;

  const TasbeehView({super.key, required this.prefs});

  @override
  State<TasbeehView> createState() => _TasbeehViewState();
}

class _TasbeehViewState extends State<TasbeehView> {
  static const List<int> _targets = <int>[33, 100, 1000];

  static const String _keyCount = 'tasbeeh_count';
  static const String _keyTotal = 'tasbeeh_total';
  static const String _keyTarget = 'tasbeeh_target';
  static const String _keyRounds = 'tasbeeh_rounds';

  int _count = 0;
  int _total = 0;
  int _target = 33;
  int _rounds = 0;

  @override
  void initState() {
    super.initState();
    _count = widget.prefs.getInt(_keyCount) ?? 0;
    _total = widget.prefs.getInt(_keyTotal) ?? 0;
    _rounds = widget.prefs.getInt(_keyRounds) ?? 0;
    final int savedTarget = widget.prefs.getInt(_keyTarget) ?? 33;
    _target = _targets.contains(savedTarget) ? savedTarget : 33;
    if (_count >= _target) {
      _count = 0;
    }
  }

  Future<void> _persist() async {
    await widget.prefs.setInt(_keyCount, _count);
    await widget.prefs.setInt(_keyTotal, _total);
    await widget.prefs.setInt(_keyTarget, _target);
    await widget.prefs.setInt(_keyRounds, _rounds);
  }

  void _tap() {
    HapticFeedback.mediumImpact();
    setState(() {
      _count++;
      _total++;
    });
    if (_count >= _target) {
      HapticFeedback.heavyImpact();
      setState(() {
        _count = 0;
        _rounds++;
      });
      _persist();
      _showRoundDone();
      return;
    }
    _persist();
  }

  void _showRoundDone() {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text('أتممت $_target تسبيحة، تقبل الله منك'),
      ),
    );
  }

  void _resetCount() {
    HapticFeedback.lightImpact();
    setState(() => _count = 0);
    _persist();
  }

  Future<void> _resetAll() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('تصفير الإجمالي'),
        content: const Text(
          'سيتم تصفير العدّاد الحالي وإجمالي التسبيحات والدورات. هل تريد المتابعة؟',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تصفير'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _count = 0;
      _total = 0;
      _rounds = 0;
    });
    await _persist();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _statCard(
                  context,
                  'إجمالي التسبيحات',
                  '$_total',
                  Icons.auto_awesome,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  context,
                  'الدورات المكتملة',
                  '$_rounds',
                  Icons.emoji_events_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'اختر عدد التسبيح',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _targets.map((int t) {
              return ChoiceChip(
                label: Text('$t'),
                selected: _target == t,
                onSelected: (_) {
                  setState(() {
                    _target = t;
                    _count = 0;
                  });
                  _persist();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double size = math.min(
                260.0,
                math.max(180.0, constraints.maxWidth - 90),
              );
              return Center(
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: size,
                        height: size,
                        child: CircularProgressIndicator(
                          value: _count / _target,
                          strokeWidth: 12,
                          backgroundColor: cs.surfaceContainerHighest,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      GestureDetector(
                        onTap: _tap,
                        child: Container(
                          width: size - 36,
                          height: size - 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primary,
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 16,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                '$_count',
                                style: TextStyle(
                                  fontSize: size * 0.26,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onPrimary,
                                ),
                              ),
                              Text(
                                'من $_target',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: cs.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.touch_app, size: 18, color: cs.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                'اضغط على الدائرة للتسبيح',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _resetCount,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('تصفير العدّ'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextButton.icon(
                  onPressed: _resetAll,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('تصفير الكل'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'يُحفظ عدّادك تلقائيًا حتى بعد إغلاق التطبيق.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: cs.primary, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
