import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/debouncer.dart';

class LeadSearchBar extends StatefulWidget {
  const LeadSearchBar({
    super.key,
    required this.initialQuery,
    required this.onSearchChanged,
  });

  final String initialQuery;
  final ValueChanged<String> onSearchChanged;

  @override
  State<LeadSearchBar> createState() => _LeadSearchBarState();
}

class _LeadSearchBarState extends State<LeadSearchBar> {
  late final TextEditingController _controller;
  final Debouncer _debouncer = Debouncer(
    delay: const Duration(milliseconds: 300),
  );

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void didUpdateWidget(covariant LeadSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery &&
        widget.initialQuery != _controller.text.trim()) {
      _controller.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debouncer.run(() => widget.onSearchChanged(value));
  }

  void _clear() {
    _controller.clear();
    _debouncer.cancel();
    setState(() {});
    widget.onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) {
        _debouncer.cancel();
        widget.onSearchChanged(value);
      },
      decoration: InputDecoration(
        hintText: 'Search by name or mobile number',
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: scheme.onSurfaceVariant,
        ),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded),
                onPressed: _clear,
              )
            : null,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
      ),
    );
  }
}
