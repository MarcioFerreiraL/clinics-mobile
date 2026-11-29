import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../access/data/access_repository.dart';
import '../../admin/presentation/widgets/admin_widgets.dart';
import '../../search/domain/money.dart';
import '../data/my_exams_repository.dart';

/// "Meus exames": gestor e atendente (com `exame.editar`) cadastram e editam as ofertas da clínica.
class MyExamsScreen extends ConsumerWidget {
  const MyExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(myExamsProvider);
    final canEdit = ref.watch(accessProvider).value?.can('exame.editar') ?? false;
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(title: const Text('Meus exames')),
      body: SafeArea(
        child: exams.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(myExamsProvider)),
          data: (list) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(myExamsProvider);
                  await ref.read(myExamsProvider.future);
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const AdminTitle('Meus', 'Exames'),
                    if (canEdit) ...[
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Novo exame'),
                        onPressed: () => showExamSheet(context, ref, existing: list),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (list.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'Nenhum exame cadastrado ainda.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      )
                    else
                      for (final e in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ExamTile(
                            exam: e,
                            canEdit: canEdit,
                            onEdit: () => showExamSheet(context, ref, exam: e, existing: list),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExamTile extends StatelessWidget {
  final ManagedExam exam;
  final bool canEdit;
  final VoidCallback onEdit;

  const _ExamTile({required this.exam, required this.canEdit, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AdminCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.examType.name,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    AdminPill(exam.examType.category, tone: AdminPillTone.info),
                    AdminPill(
                      exam.available ? 'Ativo' : 'Inativo',
                      tone: exam.available ? AdminPillTone.success : AdminPillTone.warning,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatPrice(exam.price),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          if (canEdit)
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }
}

/// Folha de cadastro/edição. [exam] nulo cria uma oferta nova; [existing] evita oferecer o mesmo exame duas vezes.
Future<void> showExamSheet(
  BuildContext context,
  WidgetRef ref, {
  ManagedExam? exam,
  required List<ManagedExam> existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _ExamSheet(exam: exam, existing: existing),
  );
}

class _ExamSheet extends ConsumerStatefulWidget {
  final ManagedExam? exam;
  final List<ManagedExam> existing;

  const _ExamSheet({required this.exam, required this.existing});

  @override
  ConsumerState<_ExamSheet> createState() => _ExamSheetState();
}

class _ExamSheetState extends ConsumerState<_ExamSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _price = TextEditingController(
    text: widget.exam == null ? '' : widget.exam!.price.toStringAsFixed(2).replaceAll('.', ','),
  );
  late final _description = TextEditingController(text: widget.exam?.description ?? '');
  late final _preparation = TextEditingController(text: widget.exam?.preparation ?? '');
  late final _payment = TextEditingController(text: widget.exam?.paymentMethods ?? '');
  late bool _available = widget.exam?.available ?? true;
  String? _examTypeId;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_price, _description, _preparation, _payment]) {
      c.dispose();
    }
    super.dispose();
  }

  /// "12,50" ou "12.50" viram 12.5; vazio ou inválido, nulo.
  double? _parsePrice(String text) =>
      double.tryParse(text.trim().replaceAll('.', '').replaceAll(',', '.')) ??
      double.tryParse(text.trim());

  Future<void> _save() async {
    final examTypeId = widget.exam?.examType.id ?? _examTypeId;
    if (!_formKey.currentState!.validate()) return;
    if (examTypeId == null) {
      setState(() => _error = 'Selecione um exame do catálogo.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(myExamsRepositoryProvider).save(
        id: widget.exam?.id,
        examTypeId: examTypeId,
        price: _parsePrice(_price.text)!,
        description: _description.text,
        preparation: _preparation.text,
        paymentMethods: _payment.text,
        available: _available,
      );
      ref.invalidate(myExamsProvider);
      if (!mounted) return;
      Navigator.pop(context);
      showAdminToast(context, widget.exam == null ? 'Exame cadastrado!' : 'Exame atualizado!');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = widget.exam != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                editing ? 'Editar exame' : 'Novo exame',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              const AdminLabel('Exame'),
              const SizedBox(height: 6),
              if (editing)
                Text(widget.exam!.examType.name, style: theme.textTheme.bodyMedium)
              else
                _catalogPicker(),
              const SizedBox(height: 14),
              const AdminLabel('Preço (R\$)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: 'Ex: 35,00'),
                validator: (v) {
                  final value = _parsePrice(v ?? '');
                  return value == null || value < 0 ? 'Informe um preço válido.' : null;
                },
              ),
              const SizedBox(height: 14),
              const AdminLabel('Descrição (opcional)'),
              const SizedBox(height: 6),
              TextFormField(controller: _description, maxLines: 3),
              const SizedBox(height: 14),
              const AdminLabel('Preparo (opcional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _preparation,
                decoration: const InputDecoration(hintText: 'Ex: Jejum de 8 horas'),
              ),
              const SizedBox(height: 14),
              const AdminLabel('Formas de pagamento (opcional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _payment,
                decoration: const InputDecoration(hintText: 'Ex: Pix, cartão, dinheiro'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Disponível para os pacientes'),
                value: _available,
                activeThumbColor: AppColors.primary,
                onChanged: (v) => setState(() => _available = v),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.error),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(editing ? 'Salvar alterações' : 'Cadastrar exame'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _catalogPicker() {
    final catalog = ref.watch(examCatalogProvider);
    return catalog.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text(e is ApiException ? e.message : 'Não foi possível carregar o catálogo.'),
      data: (items) {
        final offered = widget.existing.map((e) => e.examType.id).toSet();
        final free = items.where((i) => !offered.contains(i.id)).toList();
        if (free.isEmpty) {
          return const Text('Todos os exames do catálogo já foram cadastrados.');
        }
        return DropdownButtonFormField<String>(
          initialValue: _examTypeId,
          isExpanded: true,
          decoration: const InputDecoration(hintText: 'Selecione um exame'),
          items: [
            for (final i in free)
              DropdownMenuItem(value: i.id, child: Text('${i.name} · ${i.category}')),
          ],
          onChanged: (v) => setState(() => _examTypeId = v),
        );
      },
    );
  }
}
