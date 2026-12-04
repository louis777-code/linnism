import 'package:flutter/material.dart';

import 'linn_state.dart';
import 'linn_style.dart';
import 'linn_theme.dart';

/// A labeled dropdown with explicit feedback and Flutter [Form] validation.
///
/// Supply distinct [items] and store selections through [onChanged]. Changes to
/// [value] update the displayed selection. [itemLabel] supports custom models.
/// Loading and disabled states preserve the selection and block the menu.
class LinnDropdown<T> extends StatelessWidget {
  const LinnDropdown({
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.state = LinnState.idle,
    this.message,
    this.hintText = 'Choose an option',
    this.itemLabel,
    this.itemBuilder,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.focusNode,
    this.style,
    this.contentPadding,
    this.textStyle,
    this.dropdownIcon,
    this.labelPadding = const EdgeInsets.only(bottom: 8),
    super.key,
  });

  final String label;
  final List<T> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final LinnState state;
  final LinnThemeData? style;
  final String? message;
  final String hintText;
  final String Function(T item)? itemLabel;
  final Widget Function(BuildContext context, T item)? itemBuilder;
  final FormFieldValidator<T>? validator;
  final AutovalidateMode autovalidateMode;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;

  /// Insets around the label above the input.
  final EdgeInsetsGeometry labelPadding;
  final Widget? dropdownIcon;

  @override
  Widget build(BuildContext context) => LinnStyle.scope(context, style, _build);

  Widget _build(BuildContext context) {
    assert(
      items.toSet().length == items.length,
      'Dropdown items must be distinct.',
    );
    assert(
      value == null || items.contains(value),
      'The selected value must be in items.',
    );
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final primary = LinnStyle.fill(LinnThemeData.of(context), LinnState.idle);
    final loading = state == LinnState.loading;
    final disabled =
        !loading &&
        (state == LinnState.disabled || onChanged == null || items.isEmpty);
    final enabled =
        state.isInteractive && onChanged != null && items.isNotEmpty;
    final accent = LinnStyle.accent(context, state);
    final hasFeedback = state == LinnState.error || state == LinnState.success;
    final borderColor = hasFeedback || loading ? accent : scheme.outline;
    InputBorder border(Color color, [double width = 1]) =>
        LinnStyle.inputBorder(context, BorderSide(color: color, width: width));

    final dropdownStyle =
        theme.textTheme.bodyMedium
            ?.copyWith(fontSize: 14, height: 22 / 14, color: scheme.onSurface)
            .merge(textStyle) ??
        textStyle;
    final icon = loading
        ? LinnStateIndicator(state: state, color: accent)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasFeedback) ...[
                LinnStateIndicator(state: state, color: accent),
                const SizedBox(width: 8),
              ],
              dropdownIcon ??
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
            ],
          );
    final choices = [
      for (final item in items)
        DropdownMenuItem<T>(
          value: item,
          child:
              itemBuilder?.call(context, item) ??
              Text(
                itemLabel?.call(item) ?? item.toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        ),
    ];
    final decoration = InputDecoration(
      filled: true,
      fillColor: disabled
          ? scheme.onSurface.withValues(alpha: 0.04)
          : scheme.surface,
      hoverColor: primary.withValues(alpha: 0.035),
      contentPadding:
          contentPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      border: border(borderColor),
      enabledBorder: border(borderColor),
      focusedBorder: border(hasFeedback ? accent : primary, 2),
      disabledBorder: border(
        loading ? accent : scheme.outline.withValues(alpha: 0.4),
      ),
      errorBorder: border(LinnStyle.accent(context, LinnState.error)),
      focusedErrorBorder: border(LinnStyle.accent(context, LinnState.error), 2),
      errorStyle: TextStyle(color: LinnStyle.accent(context, LinnState.error)),
      errorMaxLines: 4,
      helperText: state == LinnState.error ? null : message,
      helperStyle: TextStyle(
        color: hasFeedback ? accent : scheme.onSurfaceVariant,
      ),
      helperMaxLines: 4,
    );
    final errorText = state == LinnState.error
        ? message ?? 'Please select an option.'
        : null;
    final hint = Text(hintText, maxLines: 1, overflow: TextOverflow.ellipsis);
    final onSelect = enabled ? onChanged : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: labelPadding,
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        Semantics(
          label: label,
          value: disabled
              ? LinnState.disabled.label
              : state == LinnState.idle
              ? null
              : state.label,
          child: LinnStyle.usesContinuousCorners(context)
              ? _LinnMenuFormField<T>(
                  initialValue: value,
                  focusNode: focusNode,
                  onChanged: onSelect,
                  validator: validator,
                  autovalidateMode: autovalidateMode,
                  forceErrorText: errorText,
                  textStyle: dropdownStyle,
                  hint: hint,
                  icon: icon,
                  choices: choices,
                  decoration: decoration,
                )
              : DropdownButtonFormField<T>(
                  initialValue: value,
                  isExpanded: true,
                  borderRadius: LinnStyle.popupRadius(context),
                  elevation: 4,
                  menuMaxHeight: 280,
                  dropdownColor: scheme.surface,
                  focusNode: focusNode,
                  onChanged: onSelect,
                  validator: validator,
                  autovalidateMode: autovalidateMode,
                  forceErrorText: errorText,
                  style: dropdownStyle,
                  hint: hint,
                  icon: icon,
                  items: choices,
                  decoration: decoration,
                ),
        ),
      ],
    );
  }
}

class _LinnMenuFormField<T> extends FormField<T> {
  _LinnMenuFormField({
    required this.onChanged,
    required this.choices,
    required this.decoration,
    required this.hint,
    required this.icon,
    this.textStyle,
    this.focusNode,
    super.initialValue,
    super.validator,
    super.autovalidateMode,
    super.forceErrorText,
  }) : super(builder: (field) => (field as _LinnMenuFieldState<T>)._control());

  final ValueChanged<T?>? onChanged;
  final List<DropdownMenuItem<T>> choices;
  final InputDecoration decoration;
  final Widget hint;
  final Widget icon;
  final TextStyle? textStyle;
  final FocusNode? focusNode;

  @override
  FormFieldState<T> createState() => _LinnMenuFieldState<T>();
}

class _LinnMenuFieldState<T> extends FormFieldState<T> {
  final _focusNode = FocusNode();
  bool _focused = false;

  _LinnMenuFormField<T> get _field => widget as _LinnMenuFormField<T>;

  DropdownMenuItem<T>? get _selected =>
      _field.choices.where((item) => item.value == value).firstOrNull;

  Future<void> _openMenu() async {
    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final origin = button.localToGlobal(Offset.zero, ancestor: overlay);
    final choice = await showMenu<DropdownMenuItem<T>>(
      context: context,
      position: RelativeRect.fromSize(origin & button.size, overlay.size),
      initialValue: _selected,
      shape: LinnStyle.popupShape(context),
      color: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      constraints: BoxConstraints.tightFor(
        width: button.size.width,
      ).copyWith(maxHeight: 280),
      clipBehavior: Clip.antiAlias,
      items: [
        for (final item in _field.choices)
          PopupMenuItem<DropdownMenuItem<T>>(
            value: item,
            enabled: item.enabled,
            child: item.child,
          ),
      ],
    );
    if (mounted && choice != null && _field.onChanged != null) {
      didChange(choice.value);
    }
  }

  Widget _control() {
    final selected = _selected;
    final enabled = _field.onChanged != null;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        focusNode: _field.focusNode ?? _focusNode,
        onFocusChange: (focused) => setState(() => _focused = focused),
        customBorder: LinnStyle.shape(context),
        onTap: enabled ? _openMenu : null,
        child: InputDecorator(
          isEmpty: selected == null,
          isFocused: _focused && enabled,
          decoration: _field.decoration.copyWith(
            enabled: enabled,
            errorText: errorText,
          ),
          child: Row(
            children: [
              Expanded(
                child: DefaultTextStyle.merge(
                  style: _field.textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: selected?.child ?? _field.hint,
                ),
              ),
              const SizedBox(width: 8),
              _field.icon,
            ],
          ),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant _LinnMenuFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      setValue(widget.initialValue);
    }
  }

  @override
  void didChange(T? value) {
    super.didChange(value);
    _field.onChanged?.call(value);
  }

  @override
  void reset() {
    super.reset();
    _field.onChanged?.call(value);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }
}
