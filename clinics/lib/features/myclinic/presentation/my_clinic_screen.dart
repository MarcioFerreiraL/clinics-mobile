import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/input_masks.dart';
import '../../../core/widgets/error_view.dart';
import '../../access/data/access_repository.dart';
import '../../admin/presentation/widgets/admin_widgets.dart';
import '../data/my_clinic_repository.dart';

/// "Minha clínica": o gestor vê e edita os dados da clínica em que está lotado.
/// Sem `clinica.editar` os campos ficam só para leitura.
class MyClinicScreen extends ConsumerWidget {
  const MyClinicScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clinic = ref.watch(myClinicProvider);
    final canEdit =
        ref.watch(accessProvider).value?.can('clinica.editar') ?? false;
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(title: const Text('Minha clínica')),
      body: SafeArea(
        child: clinic.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(myClinicProvider),
          ),
          data: (c) => _ClinicForm(clinic: c, canEdit: canEdit),
        ),
      ),
    );
  }
}

class _ClinicForm extends ConsumerStatefulWidget {
  final MyClinic clinic;
  final bool canEdit;

  const _ClinicForm({required this.clinic, required this.canEdit});

  @override
  ConsumerState<_ClinicForm> createState() => _ClinicFormState();
}

class _ClinicFormState extends ConsumerState<_ClinicForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.clinic.name);
  late final _address = TextEditingController(text: widget.clinic.address);
  late final _neighborhood = TextEditingController(
    text: widget.clinic.neighborhood ?? '',
  );
  late final _description = TextEditingController(
    text: widget.clinic.description ?? '',
  );
  late final _whatsapp = TextEditingController(
    text: _maskPhone(widget.clinic.whatsappNumber),
  );
  late final _phone = TextEditingController(
    text: _maskPhone(widget.clinic.phoneNumber),
  );

  bool _saving = false;
  String? _error;

  /// A API devolve com DDI (5581998765432); a máscara trabalha só com DDD + número.
  static String _maskPhone(String? stored) {
    if (stored == null || stored.isEmpty) return '';
    var digits = onlyDigits(stored);
    if (digits.length == 13 && digits.startsWith('55')) {
      digits = digits.substring(2);
    }
    return MaskFormatter.phone
        .formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(text: digits),
        )
        .text;
  }

  @override
  void dispose() {
    for (final c in [_name, _address, _neighborhood, _description, _whatsapp, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v, String message) =>
      v == null || v.trim().isEmpty ? message : null;

  String? _cellphone(String? v, {bool optional = false}) {
    final digits = onlyDigits(v ?? '');
    if (digits.isEmpty && optional) return null;
    return digits.length == 11 ? null : 'Informe o celular com DDD.';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(myClinicRepositoryProvider).save(
        name: _name.text,
        address: _address.text,
        whatsapp: onlyDigits(_whatsapp.text),
        description: _description.text,
        neighborhood: _neighborhood.text,
        phone: onlyDigits(_phone.text),
      );
      ref.invalidate(myClinicProvider);
      if (mounted) showAdminToast(context, 'Dados da clínica atualizados!');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const AdminTitle('Minha', 'Clínica'),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminSectionTitle('Dados da clínica'),
                    _field(_name, 'Nome da clínica',
                        validator: (v) => _required(v, 'Informe o nome da clínica.')),
                    _field(_address, 'Endereço',
                        validator: (v) => _required(v, 'Informe o endereço.')),
                    _field(_neighborhood, 'Bairro'),
                    _field(_whatsapp, 'WhatsApp da clínica',
                        keyboard: TextInputType.phone,
                        formatters: [MaskFormatter.phone],
                        validator: _cellphone),
                    _field(_phone, 'Telefone (opcional)',
                        keyboard: TextInputType.phone,
                        formatters: [MaskFormatter.phone],
                        validator: (v) => _cellphone(v, optional: true)),
                    _field(_description, 'Descrição', lines: 4),
                  ],
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.error),
                  ),
                ),
              const SizedBox(height: 16),
              if (widget.canEdit)
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Salvar alterações'),
                )
              else
                Text(
                  'Seu cargo permite apenas visualizar os dados da clínica.',
                  style: theme.textTheme.bodySmall,
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminLabel(label),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            readOnly: !widget.canEdit,
            keyboardType: keyboard,
            inputFormatters: formatters,
            maxLines: lines,
            validator: widget.canEdit ? validator : null,
          ),
        ],
      ),
    );
  }
}
