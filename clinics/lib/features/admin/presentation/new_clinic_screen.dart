import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/input_masks.dart';
import '../../../core/widgets/error_view.dart';
import '../data/admin_repository.dart';
import 'widgets/admin_widgets.dart';

/// Cadastro de clínica e da conta do gestor numa tela só. O cargo escolhido define as permissões.
class NewClinicScreen extends ConsumerStatefulWidget {
  const NewClinicScreen({super.key});

  @override
  ConsumerState<NewClinicScreen> createState() => _NewClinicScreenState();
}

class _NewClinicScreenState extends ConsumerState<NewClinicScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clinicName = TextEditingController();
  final _address = TextEditingController();
  final _neighborhood = TextEditingController();
  final _whatsapp = TextEditingController();
  final _clinicPhone = TextEditingController();
  final _description = TextEditingController();
  final _managerName = TextEditingController();
  final _managerPhone = TextEditingController();
  final _managerEmail = TextEditingController();
  final _password = TextEditingController();

  String? _positionId;
  bool _hidePassword = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _clinicName,
      _address,
      _neighborhood,
      _whatsapp,
      _clinicPhone,
      _description,
      _managerName,
      _managerPhone,
      _managerEmail,
      _password,
    ]) {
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

  Future<void> _submit(AdminMatrix matrix) async {
    if (!_formKey.currentState!.validate()) return;
    final positionId = _positionId ?? _clinicPositions(matrix).first.id;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).createClinic(
        clinicName: _clinicName.text,
        address: _address.text,
        whatsapp: onlyDigits(_whatsapp.text),
        neighborhood: _neighborhood.text,
        phone: onlyDigits(_clinicPhone.text),
        description: _description.text,
        managerName: _managerName.text,
        managerPhone: onlyDigits(_managerPhone.text),
        managerEmail: _managerEmail.text,
        managerPassword: _password.text,
        positionId: positionId,
      );
      ref.invalidate(adminAccountsProvider);
      if (!mounted) return;
      showAdminToast(context, 'Clínica e gestor cadastrados!');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<AdminPosition> _clinicPositions(AdminMatrix m) =>
      m.positions.where((p) => !p.seesAllClinics).toList();

  @override
  Widget build(BuildContext context) {
    final matrix = ref.watch(adminMatrixProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(title: const Text('Nova clínica')),
      body: SafeArea(
        child: matrix.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(adminMatrixProvider),
          ),
          data: _form,
        ),
      ),
    );
  }

  Widget _form(AdminMatrix matrix) {
    final theme = Theme.of(context);
    final positions = _clinicPositions(matrix);
    if (positions.isEmpty) {
      return const Center(child: Text('Nenhum cargo de clínica cadastrado.'));
    }
    final selected = positions.firstWhere(
      (p) => p.id == _positionId,
      orElse: () => positions.first,
    );
    final labels = {for (final p in matrix.permissions) p.key: p.label};

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const AdminTitle('Cadastrar', 'Clínica'),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminSectionTitle('Dados da clínica'),
                    _field(_clinicName, 'Nome da clínica', 'Ex: Clínica Santa Maria',
                        validator: (v) => _required(v, 'Informe o nome da clínica.')),
                    _field(_address, 'Endereço', 'Rua, número',
                        validator: (v) => _required(v, 'Informe o endereço.')),
                    _field(_neighborhood, 'Bairro (opcional)', 'Ex: Centro'),
                    _field(_whatsapp, 'WhatsApp da clínica', '(81) 99999-0000',
                        keyboard: TextInputType.phone,
                        formatters: [MaskFormatter.phone],
                        validator: _cellphone),
                    _field(_clinicPhone, 'Telefone (opcional)', '(81) 99999-0000',
                        keyboard: TextInputType.phone,
                        formatters: [MaskFormatter.phone],
                        validator: (v) => _cellphone(v, optional: true)),
                    _field(_description, 'Descrição (opcional)', 'Sobre a clínica',
                        lines: 3),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminSectionTitle('Conta do gestor'),
                    _field(_managerName, 'Nome completo', 'Ex: Ana Souza',
                        validator: (v) => _required(v, 'Informe o nome do gestor.')),
                    _field(_managerPhone, 'Celular de login', '(81) 99999-0000',
                        keyboard: TextInputType.phone,
                        formatters: [MaskFormatter.phone],
                        validator: _cellphone),
                    _field(_managerEmail, 'E-mail', 'gestor@email.com',
                        keyboard: TextInputType.emailAddress,
                        validator: (v) {
                          final t = v?.trim() ?? '';
                          return t.contains('@') && t.contains('.')
                              ? null
                              : 'Informe um e-mail válido.';
                        }),
                    _field(
                      _password,
                      'Senha provisória',
                      'Mín. 8 caracteres, com letras e números',
                      obscure: _hidePassword,
                      suffix: IconButton(
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                      validator: (v) {
                        final t = v ?? '';
                        final ok = t.length >= 8 &&
                            RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(t) &&
                            RegExp(r'\d').hasMatch(t);
                        return ok
                            ? null
                            : 'Use ao menos 8 caracteres, com letras e números.';
                      },
                    ),
                    const SizedBox(height: 4),
                    const AdminLabel('Cargo e permissões'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in positions)
                          ChoiceChip(
                            label: Text(p.name),
                            selected: p.id == selected.id,
                            selectedColor: AppColors.atmosphericBlue,
                            backgroundColor: AppColors.surfaceWhite,
                            showCheckmark: false,
                            shape: const StadiumBorder(),
                            side: BorderSide(
                              color: p.id == selected.id
                                  ? AppColors.primary
                                  : AppColors.borderOutline,
                            ),
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: p.id == selected.id
                                  ? AppColors.primary
                                  : AppColors.slateSecondary,
                            ),
                            onSelected: (_) => setState(() => _positionId = p.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCanvas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderOutline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Este cargo pode:',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (selected.permissions.isEmpty)
                            Text('Nenhuma permissão.', style: theme.textTheme.bodySmall)
                          else
                            for (final key in selected.permissions)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.check, size: 16, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        labels[key] ?? key,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          const SizedBox(height: 6),
                          Text(
                            'Para mudar o que o cargo permite, use a aba Permissões.',
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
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
              ElevatedButton(
                onPressed: _saving ? null : () => _submit(matrix),
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Cadastrar clínica e gestor'),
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
    String label,
    String hint, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffix,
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
            keyboardType: keyboard,
            inputFormatters: formatters,
            obscureText: obscure,
            maxLines: obscure ? 1 : lines,
            validator: validator,
            decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
          ),
        ],
      ),
    );
  }
}
