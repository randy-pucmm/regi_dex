import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_sheet.dart';
import 'catalog_search_field.dart';

/// Abre la hoja de búsqueda desde la barra inferior del catálogo. No pone el
/// foco en el campo: el teclado solo se abre al tocarlo.
Future<void> showCatalogSearch(BuildContext context) => showRegiSheet<void>(
  context,
  title: context.l10n.searchAction,
  builder: (context) => const CatalogSearchPanel(),
);

/// Campo de búsqueda por nombre o número nacional y «Listo», para mostrar
/// dentro de una hoja de Regi. La lista del catálogo se actualiza detrás a
/// medida que se escribe.
class CatalogSearchPanel extends StatelessWidget {
  const CatalogSearchPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const CatalogSearchField(
          key: ValueKey('catalog-search'),
          onPanel: true,
        ),
        HexChoice(
          label: context.l10n.done,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
