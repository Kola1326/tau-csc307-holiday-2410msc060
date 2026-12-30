import 'package:material_ui/material_ui.dart';
import '../services/converter.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/empty_state.dart';
import '../widgets/result_card.dart';

class UnitConverterTab extends StatefulWidget {
  const UnitConverterTab({super.key});

  @override
  State<UnitConverterTab> createState() => _UnitConverterTabState();
}

class _UnitConverterTabState extends State<UnitConverterTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // keep the input when switching tabs

  final _inputController = TextEditingController();

  UnitCategory _category = UnitCategory.temperature;
  String _from = '°C';
  String _to = '°F';

  static const _units = {
    UnitCategory.temperature: ['°C', '°F', 'K'],
    UnitCategory.length: ['m', 'ft', 'cm'],
    UnitCategory.weight: ['kg', 'lb'],
  };

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _onCategoryChanged(UnitCategory cat) {
    setState(() {
      _category = cat;
      final list = _units[cat]!;
      _from = list.first;
      _to = list[1];
    });
  }

  void _swap() {
    setState(() {
      final t = _from;
      _from = _to;
      _to = t;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final units = _units[_category]!;

    final text = _inputController.text.trim();
    final value = parseFinite(text);
    String? error;
    double? result;
    if (value != null) {
      error = Converter.validate(_category, _from, value);
      if (error == null) {
        result = Converter.convert(
          category: _category,
          from: _from,
          to: _to,
          value: value,
        );
        // A huge input can overflow to Infinity during conversion.
        if (!result!.isFinite) error = 'Number is too large';
      }
    } else if (text.isNotEmpty) {
      error = 'Enter a valid number';
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<UnitCategory>(
                segments: const [
                  ButtonSegment(
                    value: UnitCategory.temperature,
                    label: Text('Temp'),
                  ),
                  ButtonSegment(
                    value: UnitCategory.length,
                    label: Text('Length'),
                  ),
                  ButtonSegment(
                    value: UnitCategory.weight,
                    label: Text('Weight'),
                  ),
                ],
                showSelectedIcon: false,
                selected: {_category},
                onSelectionChanged: (s) => _onCategoryChanged(s.first),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppDropdown(
                              label: 'From',
                              value: _from,
                              options: units,
                              onChanged: (v) => setState(() => _from = v),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: _swap,
                            icon: const Icon(Icons.swap_horiz),
                            tooltip: 'Swap units',
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppDropdown(
                              label: 'To',
                              value: _to,
                              options: units,
                              onChanged: (v) => setState(() => _to = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _inputController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        style: theme.textTheme.headlineSmall,
                        decoration: InputDecoration(
                          errorText: error,
                          labelText: 'Value',
                          hintText: 'e.g. 100',
                          prefixIcon: const Icon(Icons.edit_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (result != null && error == null)
                ResultCard(
                  label: '${formatNumber(value!)} $_from equals',
                  value: '${formatNumber(result)} $_to',
                  caption: Converter.formulaFor(
                    category: _category,
                    from: _from,
                    to: _to,
                  ),
                  icon: Icons.check_circle_outline,
                )
              else
                const EmptyState(message: 'Type a valid value to convert.'),
            ],
          ),
        ),
      ),
    );
  }
}
