import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../search/domain/money.dart';
import '../../domain/clinic_detail.dart';

/// Cardápio de exames da clínica: chips de categoria no topo e, abaixo, as seções com nome, preparo e preço.
class ClinicExamsTab extends StatefulWidget {
  final List<ClinicExam> exams;

  const ClinicExamsTab({super.key, required this.exams});

  @override
  State<ClinicExamsTab> createState() => _ClinicExamsTabState();
}

class _ClinicExamsTabState extends State<ClinicExamsTab> {
  static const _all = 'Todos';
  String _selected = _all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exams = widget.exams;
    if (exams.isEmpty) {
      return const Center(child: Text('Nenhum exame cadastrado no momento.'));
    }

    // Categorias na ordem em que aparecem; só mostra o filtro quando há mais de uma.
    final categories = <String>[];
    for (final e in exams) {
      if (!categories.contains(e.examType.category)) categories.add(e.examType.category);
    }
    final selected = categories.contains(_selected) ? _selected : _all;
    final shown = selected == _all
        ? categories
        : [selected];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (categories.length > 1)
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final label = i == 0 ? _all : categories[i - 1];
                final on = label == selected;
                return ChoiceChip(
                  label: Text(label),
                  selected: on,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceWhite,
                  shape: const StadiumBorder(),
                  side: BorderSide(color: on ? AppColors.primary : AppColors.borderOutline),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: on ? Colors.white : AppColors.slateDeep,
                  ),
                  onSelected: (_) => setState(() => _selected = label),
                );
              },
            ),
          ),
        for (final category in shown) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          for (final exam in exams.where((e) => e.examType.category == category))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ExamCard(exam: exam),
            ),
        ],
      ],
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ClinicExam exam;

  const _ExamCard({required this.exam});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = (exam.preparation ?? '').trim();
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/exam/${exam.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderOutline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.examType.name,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (detail.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if ((exam.paymentMethods ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCanvas,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(exam.paymentMethods!.trim(), style: theme.textTheme.labelSmall),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatPrice(exam.price),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
