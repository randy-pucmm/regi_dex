import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/regi_colors.dart';
import 'catalog_search.dart';
import '../../../l10n/l10n.dart';

/// Campo de búsqueda del catálogo: nombre («pika») o número nacional («25»,
/// «#025»). Cada cambio llega a [CatalogSearch] con su debounce de 350 ms; el
/// botón de borrar limpia la búsqueda al instante. Con [onPanel] usa los colores
/// del panel oscuro de las hojas en lugar de los de la pantalla.
class CatalogSearchField extends ConsumerStatefulWidget {
  const CatalogSearchField({super.key, this.onPanel = false});

  final bool onPanel;

  @override
  ConsumerState<CatalogSearchField> createState() => _CatalogSearchFieldState();
}

class _CatalogSearchFieldState extends ConsumerState<CatalogSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Si ya había una búsqueda vigente (se volvió a la pantalla) se retoma.
    _controller = TextEditingController(
      text: ref.read(catalogQueryProvider).search,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(catalogQueryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    final ink = widget.onPanel ? RegiInk.onShell : regi.onScreen;
    final frame = widget.onPanel ? RegiInk.onShellMuted : regi.frame;
    final accent = widget.onPanel ? RegiInk.onShell : regi.accent;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: frame, width: 1.5),
    );
    return TextField(
      controller: _controller,
      onChanged: ref.read(catalogQueryProvider.notifier).setText,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      enableSuggestions: false,
      style: TextStyle(color: ink),
      cursorColor: ink,
      decoration: InputDecoration(
        labelText: context.l10n.searchLabel,
        hintText: context.l10n.searchHint,
        labelStyle: TextStyle(color: ink),
        hintStyle: TextStyle(color: ink.withValues(alpha: 0.7)),
        prefixIcon: Icon(Icons.search, color: ink),
        suffixIcon: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: context.l10n.clearSearch,
                  icon: Icon(Icons.close, color: ink),
                  onPressed: _clear,
                ),
        ),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: accent, width: 2.5),
        ),
        border: border,
      ),
    );
  }
}
