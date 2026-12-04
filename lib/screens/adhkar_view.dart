import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/adhkar_data.dart';
import '../models/dhikr.dart';

class AdhkarView extends StatefulWidget {
  final SharedPreferences prefs;
  final String period;

  const AdhkarView({super.key, required this.prefs, required this.period});

  @override
  State<AdhkarView> createState() => _AdhkarViewState();
}

class _AdhkarViewState extends State<AdhkarView> {
  late final List<Dhikr> _items;
  late final List<int> _counts;
  late final String _prefix;

  @override
  void initState() {
    super.initState();
    _items = widget.period == 'morning' ? morningAdhkar : eveningAdhkar;
    _prefix = 'adhkar_${widget.period}_';
    _counts = List<int>.generate(
      _items.length,
      (int i) => widget.prefs.getInt('$_prefix$i') ?? 0,
    );
  }

  int get _completed {
    int done = 0;
    for (int i = 0; i < _items.length; i++) {
      if (_counts[i] >= _items[i].repeat) {
        done++;
      }
    }
    return done;
  }

  void _increment(int index) {
    if (_counts[index] >= _items[index].repeat) return;
    setState(() {
      _counts[index] = _counts[index] + 1;
    });
    HapticFeedback.selectionClick();
    widget.prefs.setInt('$_prefix$index', _counts[index]);
  }

  void _resetOne(int index) {
    setState(() {
      _counts[index] = 0;
    });
    HapticFeedback.lightImpact();
    widget.prefs.setInt('$_prefix$index', 0);
  }

  Future<void> _resetAll() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('تصفير الأذكار'),
        content: const Text(
          'سيتم تصفير عدّاد جميع الأذكار في هذه الصفحة. هل تريد المتابعة؟',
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
    for (int i = 0; i < _items.length; i++) {
      _counts[i] = 0;
      await widget.prefs.setInt('$_prefix$i', 0);
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;
    final double progress = _items.isEmpty ? 0.0 : _completed / _items.length;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'أكملت $_completed من ${_items.length}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _resetAll,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('تصفير'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: cs.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            itemCount: _items.length,
            itemBuilder: (BuildContext context, int index) =>
                _buildCard(context, index),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context, int index) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;
    final Dhikr item = _items[index];
    final bool done = _counts[index] >= item.repeat;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: done ? cs.primaryContainer : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: done ? null : () => _increment(index),
          onLongPress: () => _resetOne(index),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  item.text,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.9,
                    fontWeight: FontWeight.w500,
                    color: done ? cs.onPrimaryContainer : cs.onSurface,
                  ),
                ),
                if (item.virtue != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    item.virtue!,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: done ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                      height: 1.6,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: done ? cs.primary : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_counts[index]} / ${item.repeat}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: done ? cs.onPrimary : cs.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (done)
                      Row(
                        children: <Widget>[
                          Icon(Icons.check_circle, color: cs.primary, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            'تم',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        'اضغط للتسبيح',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
