import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/core/widgets/error_view.dart';
import 'package:dealhunter/core/widgets/loading_view.dart';
import 'package:dealhunter/features/categories/presentation/categories_view_model.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/publish_deal_use_case.dart';
import 'package:dealhunter/features/deals/presentation/deal_detail_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deal_manage_view_model.dart';
import 'package:dealhunter/features/stores/presentation/stores_view_model.dart';

/// Formulario para publicar (sin [dealId]) o editar (con [dealId]) una oferta.
///
/// Solo valida el formato de los campos. Las reglas de negocio viven en
/// PublishDealUseCase, que se ejecuta dentro de DealManageViewModel.
class NewDealPage extends StatefulWidget {
  const NewDealPage({super.key, this.dealId});

  /// null = publicar; con valor = editar esa oferta.
  final String? dealId;

  @override
  State<NewDealPage> createState() => _NewDealPageState();
}

class _NewDealPageState extends State<NewDealPage> {
  static const _fieldGap = SizedBox(height: 16);
  static const _maxYearsAhead = 1;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _dealPriceController = TextEditingController();
  final _urlController = TextEditingController();
  final _expiresController = TextEditingController();
  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  DateTime? _expiresAt;
  String? _storeId;
  String? _categoryId;

  /// Solo en modo editar: true mientras se trae la oferta para precargarla.
  bool _isLoadingDeal = false;
  String? _loadError;

  bool get _isEditing => widget.dealId != null;

  @override
  void initState() {
    super.initState();
    _isLoadingDeal = _isEditing;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadCatalogs();
      if (_isEditing) _loadDealForEdit();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _originalPriceController.dispose();
    _dealPriceController.dispose();
    _urlController.dispose();
    _expiresController.dispose();
    super.dispose();
  }

  /// Tiendas y categorias para los dropdowns (solo si aun no estan cargadas).
  void _loadCatalogs() {
    final stores = context.read<StoresViewModel>();
    if (stores.stores.isEmpty) stores.loadStores();
    final categories = context.read<CategoriesViewModel>();
    if (categories.categories.isEmpty) categories.loadCategories();
  }

  Future<void> _loadDealForEdit() async {
    final id = widget.dealId;
    if (id == null) return;

    setState(() {
      _isLoadingDeal = true;
      _loadError = null;
    });

    final detail = context.read<DealDetailViewModel>();
    // Si el detalle ya tiene esta oferta, se reutiliza sin volver a pedirla.
    if (detail.deal?.id != id) {
      await detail.load(id);
    }
    if (!mounted) return;

    final deal = detail.deal;
    if (deal == null || deal.id != id) {
      setState(() {
        _isLoadingDeal = false;
        _loadError =
            detail.errorMessage ?? 'No se pudo cargar la oferta para editarla.';
      });
      return;
    }

    _fillForm(deal);
    setState(() => _isLoadingDeal = false);
  }

  void _fillForm(Deal deal) {
    _titleController.text = deal.title;
    _descriptionController.text = deal.description ?? '';
    _originalPriceController.text = deal.originalPrice.toStringAsFixed(2);
    _dealPriceController.text = deal.dealPrice.toStringAsFixed(2);
    _urlController.text = deal.dealUrl ?? '';
    _expiresAt = deal.expiresAt;
    _expiresController.text = _dateFormat.format(deal.expiresAt);
    _storeId = deal.storeId;
    _categoryId = deal.categoryId;
  }

  Future<void> _pickExpiration() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(now.year + _maxYearsAhead, now.month, now.day);

    var initial = _expiresAt ?? now.add(const Duration(days: 1));
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Fecha de expiración',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: 'Hora de expiración',
    );
    if (time == null || !mounted) return;

    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      _expiresAt = picked;
      _expiresController.text = _dateFormat.format(picked);
    });
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final manage = context.read<DealManageViewModel>();
    final originalPrice = _parsePrice(_originalPriceController.text)!;
    final dealPrice = _parsePrice(_dealPriceController.text)!;
    final dealId = widget.dealId;

    final ok = dealId == null
        ? await manage.createDeal(
            title: _titleController.text,
            description: _descriptionController.text,
            originalPrice: originalPrice,
            dealPrice: dealPrice,
            dealUrl: _urlController.text,
            expiresAt: _expiresAt!,
            storeId: _storeId!,
            categoryId: _categoryId!,
          )
        : await manage.updateDeal(
            id: dealId,
            title: _titleController.text,
            description: _descriptionController.text,
            originalPrice: originalPrice,
            dealPrice: dealPrice,
            dealUrl: _urlController.text,
            expiresAt: _expiresAt!,
            storeId: _storeId!,
            categoryId: _categoryId!,
          );

    // El aviso va DESPUES del await y solo si la pantalla sigue montada.
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            dealId == null ? 'Oferta publicada' : 'Oferta actualizada',
          ),
        ),
      );
      context.pop(true);
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(manage.errorMessage ?? 'No se pudo guardar la oferta.'),
        ),
      );
    }
  }

  // ===== Validaciones de formato del formulario =====

  double? _parsePrice(String? text) {
    final value = double.tryParse((text ?? '').trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite) return null;
    return value;
  }

  String? _validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Escribe un título';
    if (text.length < PublishDealUseCase.minTitleLength) {
      return 'El título debe tener al menos '
          '${PublishDealUseCase.minTitleLength} caracteres';
    }
    return null;
  }

  String? _validateOriginalPrice(String? value) {
    final price = _parsePrice(value);
    if (price == null) return 'Escribe un número válido';
    if (price <= 0) return 'El precio original debe ser mayor que 0';
    return null;
  }

  String? _validateDealPrice(String? value) {
    final price = _parsePrice(value);
    if (price == null) return 'Escribe un número válido';
    if (price < 0) return 'El precio de oferta no puede ser negativo';
    final original = _parsePrice(_originalPriceController.text);
    if (original != null && price >= original) {
      return 'Debe ser menor que el precio original';
    }
    return null;
  }

  String? _validateUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    final isWeb =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return isWeb ? null : 'El enlace debe empezar con http:// o https://';
  }

  String? _validateExpiration(String? _) {
    return _expiresAt == null ? 'Elige la fecha de expiración' : null;
  }

  // ===== Interfaz =====

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<DealManageViewModel>().isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar oferta' : 'Publicar oferta'),
      ),
      body: _buildBody(isSaving),
    );
  }

  Widget _buildBody(bool isSaving) {
    if (_isLoadingDeal) return const LoadingView();

    final loadError = _loadError;
    if (loadError != null) {
      return ErrorView(message: loadError, onRetry: _loadDealForEdit);
    }

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: _validateTitle,
            ),
            _fieldGap,
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            _fieldGap,
            TextFormField(
              controller: _originalPriceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Precio original',
                prefixText: r'$ ',
                border: OutlineInputBorder(),
              ),
              validator: _validateOriginalPrice,
            ),
            _fieldGap,
            TextFormField(
              controller: _dealPriceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Precio de oferta',
                prefixText: r'$ ',
                helperText: 'El porcentaje de descuento se calcula solo.',
                border: OutlineInputBorder(),
              ),
              validator: _validateDealPrice,
            ),
            _fieldGap,
            TextFormField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Enlace de la oferta (opcional)',
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
              validator: _validateUrl,
            ),
            _fieldGap,
            TextFormField(
              controller: _expiresController,
              readOnly: true,
              onTap: _pickExpiration,
              decoration: const InputDecoration(
                labelText: 'Fecha y hora de expiración',
                suffixIcon: Icon(Icons.event),
                border: OutlineInputBorder(),
              ),
              validator: _validateExpiration,
            ),
            _fieldGap,
            _buildStoreField(),
            _fieldGap,
            _buildCategoryField(),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: isSaving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              icon: isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isSaving ? 'Guardando...' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreField() {
    final vm = context.watch<StoresViewModel>();
    if (vm.state == ViewState.error) {
      return _CatalogError(
        message: vm.errorMessage ?? 'No se pudieron cargar las tiendas.',
        onRetry: vm.loadStores,
      );
    }
    if (vm.state == ViewState.empty) {
      return const _CatalogNotice(message: 'No hay tiendas disponibles.');
    }

    final isLoading = vm.isLoading || vm.stores.isEmpty;
    final hasSelected = vm.stores.any((store) => store.id == _storeId);

    return DropdownButtonFormField<String>(
      // Se vuelve a crear cuando llega la lista, para tomar el valor inicial.
      key: ValueKey('stores-${vm.stores.length}'),
      initialValue: hasSelected ? _storeId : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Tienda',
        helperText: isLoading ? 'Cargando tiendas...' : null,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final store in vm.stores)
          DropdownMenuItem(
            value: store.id,
            child: Text(store.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: isLoading ? null : (value) => setState(() => _storeId = value),
      validator: (value) => value == null ? 'Elige una tienda' : null,
    );
  }

  Widget _buildCategoryField() {
    final vm = context.watch<CategoriesViewModel>();
    if (vm.state == ViewState.error) {
      return _CatalogError(
        message: vm.errorMessage ?? 'No se pudieron cargar las categorías.',
        onRetry: vm.loadCategories,
      );
    }
    if (vm.state == ViewState.empty) {
      return const _CatalogNotice(message: 'No hay categorías disponibles.');
    }

    final isLoading = vm.isLoading || vm.categories.isEmpty;
    final hasSelected = vm.categories.any((item) => item.id == _categoryId);

    return DropdownButtonFormField<String>(
      key: ValueKey('categories-${vm.categories.length}'),
      initialValue: hasSelected ? _categoryId : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Categoría',
        helperText: isLoading ? 'Cargando categorías...' : null,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final category in vm.categories)
          DropdownMenuItem(
            value: category.id,
            child: Text(category.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: isLoading
          ? null
          : (value) => setState(() => _categoryId = value),
      validator: (value) => value == null ? 'Elige una categoría' : null,
    );
  }
}

/// Aviso cuando una lista de apoyo (tiendas o categorias) vino vacia.
class _CatalogNotice extends StatelessWidget {
  const _CatalogNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.info_outline),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
      ],
    );
  }
}

/// Error al cargar tiendas o categorias, con boton Reintentar.
class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
        TextButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    );
  }
}
