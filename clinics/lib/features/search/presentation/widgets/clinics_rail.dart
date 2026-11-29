import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/search_repository.dart';

/// Faixa "Clínicas" acima dos exames: aparece só quando o texto buscado combina com o nome de alguma clínica.
class ClinicsRail extends ConsumerWidget {
  final String query;

  const ClinicsRail({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (query.isEmpty) return const SizedBox.shrink();
    final clinics = ref.watch(clinicSearchProvider(query)).value;
    if (clinics == null || clinics.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Clínicas',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          SizedBox(
            height: 104,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: clinics.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) => _ClinicCard(clinic: clinics[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClinicCard extends StatelessWidget {
  final ClinicSearchResult clinic;

  const _ClinicCard({required this.clinic});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/clinic/${clinic.id}'),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCanvas,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderOutline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              clinic.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (clinic.neighborhood != null)
              Text(clinic.neighborhood!, style: theme.textTheme.bodySmall),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.star, size: 14, color: AppColors.warningText),
                const SizedBox(width: 2),
                Text(clinic.rating.toStringAsFixed(1), style: theme.textTheme.labelSmall),
                const SizedBox(width: 8),
                Text(
                  clinic.openNow ? 'Aberta' : 'Fechada',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: clinic.openNow ? AppColors.successText : AppColors.slateSecondary,
                  ),
                ),
                const Spacer(),
                Text('${clinic.examsCount} exames', style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
