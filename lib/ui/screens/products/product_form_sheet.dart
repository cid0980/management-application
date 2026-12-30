import '../../../domain/shops/permissions.dart';
import '../../widgets/contact_person_form.dart';
import '../../widgets/typed_count.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../domain/common/contact_links.dart';
import '../../../domain/products/stock_movement.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/plain_notes.dart';
import '../../widgets/discard_guard.dart';

import '../../widgets/field_help.dart' show HelpAbove, HelpTitle;

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../widgets/margins.dart';

import '../../../data/shop_photos.dart' show isShopPhoto;
import '../../../data/photo_uploader.dart';
import '../../widgets/photo_strip.dart';

import '../../../domain/common/money.dart';

import '../../widgets/fact_icons.dart';
import '../../widgets/next_when_full.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../data/product_repository.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/shop_ui.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/products/compatible_models.dart';
import '../../../domain/products/product.dart';
import '../../../domain/products/product_validation.dart';
import '../../../domain/settings/option_learning.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../domain/settings/option_set.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/form_jump.dart';
import '../../theme/label_above_border.dart' show boxIcon;
import '../../widgets/bar_safe_area.dart';

/// ADDING A PRODUCT
///
/// Four short sections: what it is, what it costs, when to reorder, and a
/// photo.
///
/// **There is no stock field on this form.** That is deliberate and it is the
/// one thing worth knowing about this screen. Stock changes through a
/// movement, with a reason, from the detail page — so a new product starts at
/// zero and its first delivery is a `received` line that says where the stock
/// came from. A count typed into a form has no history behind it, and "the
/// system says three and I counted five" then has no answer.
Future<void> openProductSheet(BuildContext context, {Product? existing}) async {
  // Adding and editing products is a role switch (permissions.dart).
  if (!mayOrSay(context, Perm.productEdit)) return;
  final repo = context.read<ProductRepository>();
  final settings = context.read<SettingsRepository>();
  final drafts = context.read<DraftStore>();
  // Optional: without it the form has no photo slots (a test may pump it
  // bare).
  PhotoUploader? photos;
  try {
    photos = context.read<PhotoUploader>();
  } on ProviderNotFoundException {
    photos = null;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // No swipe-down close: a slip of the thumb lost a half-filled form
    // (owner, 2026-12-17). Back, a tap outside and the X close it, and
    // they ask first once something was typed (DiscardGuard.guardClose).
    showDragHandle: false,
    enableDrag: false,
    useSafeArea: true,
    // Over the whole app, not inside the tab, so the bottom bar does not
    // sit under the form's own buttons.
    useRootNavigator: true,
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider<ProductRepository>.value(value: repo),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        Provider<DraftStore>.value(value: drafts),
        if (photos != null) Provider<PhotoUploader>.value(value: photos),
      ],
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: ProductForm(existing: existing),
      ),
    ),
  );
}

class ProductForm extends StatefulWidget {
  const ProductForm({super.key, this.existing});

  final Product? existing;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm>
    with DiscardGuard<ProductForm> {
  final _c = <String, TextEditingController>{};
  final _photos = <String>[];

  String _category = '';
  ProductValidation _result = const ProductValidation({}, {});
  bool _submitted = false;

  /// The supplier's number was typed and is not one WhatsApp could use.
  String? _phoneError;

  /// True while a save is going: a second tap on Save does nothing, so one
  /// tap is one product and one opening stock (bug review 2).
  bool _saving = false;

  /// The new product's id and time, made once. A save tried again (after
  /// "not confirmed") writes the same record, never a second one.
  String? _newId;
  DateTime? _newAt;

  String get _draftKey => draftKey('product', id: widget.existing?.id);

  /// Every change is written to the draft as it is typed, so closing the
  /// sheet by accident loses nothing.
  @override
  // Only a new one is filled back in from its draft; an edit is not.
  bool get keepsDraftOnClose => widget.existing == null;

  @override
  void initState() {
    super.initState();
    for (final f in _fields) {
      _c[f] = TextEditingController()..addListener(_recompute);
    }
    final e = widget.existing;
    if (e != null) {
      _c['name']!.text = e.name;
      _c['brand']!.text = e.brand;
      _c['variant']!.text = e.variant;
      _c['compatibleModels']!.text = modelListText(e.compatibleModels);
      _c['colour']!.text = e.colour;
      _c['sku']!.text = e.sku;
      _c['supplier']!.text = e.supplier;
      _c['costPrice']!.text = _money(e.costPrice);
      _c['sellingPrice']!.text = _money(e.sellingPrice);
      _c['mrp']!.text = _money(e.mrp);
      _c['reorderLevel']!.text = e.reorderLevel == 0 ? '' : '${e.reorderLevel}';
      _c['reorderQuantity']!.text = e.reorderQuantity == 0
          ? ''
          : '${e.reorderQuantity}';
      _c['supplierPhone']!.text = _phoneOf(e.supplier);
      _c['notes']!.text = e.notes;
      _category = e.category;
      _photos.addAll(e.photos.where(isShopPhoto));
    } else {
      _restoreDraft();
    }
    _recompute();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  static String _money(num v) => v == 0 ? '' : v.toString();

  Future<void> _restoreDraft() async {
    final draft = await context.read<DraftStore>().read(_draftKey);
    if (draft == null || draft.isEmpty || !mounted) return;
    setState(() {
      for (final entry in draft.values.entries) {
        final c = _c[entry.key];
        if (c != null) c.text = (entry.value ?? '').toString();
      }
      _category = (draft.values['category'] ?? '').toString();
      final photos = draft.values['photos'];
      if (photos is Iterable) {
        _photos
          ..clear()
          ..addAll(photos.map((p) => '$p').where(isShopPhoto));
      }
    });
    _recompute();
  }

  void _saveDraft() {
    context.read<DraftStore>().write(_draftKey, {
      for (final e in _c.entries) e.key: e.value.text,
      'category': _category,
      'photos': _photos,
    });
  }

  Product _asProduct() => Product(
    id: widget.existing?.id ?? 'new',
    name: _c['name']!.text.trim(),
    brand: _c['brand']!.text.trim(),
    category: _category,
    variant: _c['variant']!.text.trim(),
    compatibleModels: parseModelList(_c['compatibleModels']!.text),
    colour: _c['colour']!.text.trim(),
    sku: _c['sku']!.text.trim(),
    supplier: _c['supplier']!.text.trim(),
    costPrice: asAmount(_c['costPrice']!.text),
    sellingPrice: asAmount(_c['sellingPrice']!.text),
    mrp: asAmount(_c['mrp']!.text),
    // Whatever the record already has. The form never sets it.
    stockCount: widget.existing?.stockCount ?? 0,
    reorderLevel: int.tryParse(_c['reorderLevel']!.text.trim()) ?? 0,
    reorderQuantity: int.tryParse(_c['reorderQuantity']!.text.trim()) ?? 0,
    photos: List.of(_photos),
    labelNumber: widget.existing?.labelNumber,
    notes: _c['notes']!.text.trim(),
    createdAt: widget.existing?.createdAt,
    // Carried, not reset: an edit of a hidden product used to put it back
    // on the lists (X1).
    hidden: widget.existing?.hidden ?? false,
    deleted: widget.existing?.deleted ?? false,
  );

  void _recompute() {
    final repo = context.read<ProductRepository>();
    setState(() {
      _result = validateProduct(_asProduct(), existing: repo.products);
    });
    _saveDraft();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _saveOnce();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveOnce() async {
    final product = _asProduct();
    final repo = context.read<ProductRepository>();
    final result = validateProduct(product, existing: repo.products);
    setState(() {
      _submitted = true;
      _result = result;
    });
    if (!result.isValid) {
      // To the first field that needs something; its error is under it.
      final firstError = ruleText(context, result.errors.values.first);
      final said = ScaffoldMessenger.of(context);
      final jumped = await jumpToFirstError(
        context,
        result.errors.keys.map((rule) => Key('product-$rule')),
      );
      if (!jumped) said.showSnackBar(SnackBar(content: Text(firstError)));
      return;
    }

    // A number that WhatsApp would refuse is said here, not found out when a
    // low-stock message goes nowhere.
    final phone = _c['supplierPhone']!.text.trim();
    if (product.supplier.isNotEmpty &&
        phone.isNotEmpty &&
        whatsAppNumber(phone) == null) {
      setState(() => _phoneError = context.l10n.enterValidNumber);
      await jumpToFirstError(context, [const Key('product-supplierPhone')]);
      return;
    }
    if (_phoneError != null) setState(() => _phoneError = null);

    final drafts = context.read<DraftStore>();
    final settings = context.read<SettingsRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Read before any await below.
    final openingReason = context.l10n.reasonOpeningStock;
    final who = context.read<AuthState>().user?.label;

    final stored = await guardSave(
      context,
      () => repo.save(
        product.id == 'new'
            ? Product.fromMap(
                _newId ??= 'p-${DateTime.now().millisecondsSinceEpoch}',
                {
                  ...product.toMap(),
                  'createdAt': (_newAt ??= DateTime.now()).toIso8601String(),
                },
              )
            : product,
      ),
    );
    if (stored == null) {
      return;
    }
    await drafts.clear(_draftKey);

    // The opening count, as the first delivery. Failing here does not undo
    // the product: it is on the list, and Receive on its page does the same.
    final opening = widget.existing == null
        ? int.tryParse(_c['openingStock']!.text.trim()) ?? 0
        : 0;
    var openingAdded = true;
    if (opening > 0) {
      openingAdded = await _addOpening(
        repo,
        stored.id,
        StockMovement(
          kind: StockMoveKind.received,
          quantity: opening,
          reason: openingReason,
          at: DateTime.now(),
          by: who,
        ),
      );
    }
    // The supplier's number, kept with the supplier for next time.
    if (product.supplier.isNotEmpty &&
        phone != settings.settings.supplierPhone(product.supplier)) {
      await settings.setSupplierPhone(product.supplier, phone);
    }

    // Filed AFTER the save, and nothing waits on it.
    final filing = settings.learn(
      productValues(
        brand: product.brand,
        category: product.category,
        colour: product.colour,
        supplier: product.supplier,
      ),
    );

    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          !openingAdded
              ? context.l10n.openingStockNotAdded(stored.title)
              : widget.existing == null && opening == 0
              ? context.l10n.savedReceiveStock(stored.title)
              : context.l10n.savedNamed(stored.title),
        ),
      ),
    );

    final filed = await filing;
    if (!mounted || !filed.wroteSomething) return;
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.addedToShopLists(filed.added))),
    );
  }

  @override
  String formState() => formFingerprint(_asProduct().toMap());

  /// The X: asks only when something was changed (report 2 #8).
  Future<void> _discard() {
    final drafts = context.read<DraftStore>();
    return closeForm(onDiscard: () => drafts.clear(_draftKey));
  }

  @override
  Widget build(BuildContext context) {
    final product = _asProduct();
    final errors = _submitted
        ? ruleTexts(context, _result.errors)
        : <String, String>{};

    final wholeForm = Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null
              ? context.l10n.addAProduct
              : context.l10n.editProduct,
        ),
        leading: IconButton(
          key: const Key('form-close'),
          icon: const Icon(SolarIconsOutline.closeCircle),
          tooltip: context.l10n.discardThisDraft,
          onPressed: _discard,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Section(context.l10n.whatItIs, [
            _field(
              'name',
              context.l10n.name,
              errors,
              help: context.l10n.whatTheCounterSearches,
              required: true,
            ),
            _field('brand', context.l10n.brand, errors),
            PickRow(
              typed: _c['brand']!.text,
              keyPrefix: 'brand',
              values: byUse(
                _shopSettings.list(OptionKind.brands).values,
                context.read<ProductRepository>().products.map((p) => p.brand),
              ),
              onPicked: (v) {
                _c['brand']!.text = v;
                _recompute();
              },
              // A new brand, from here: saved to the list and picked (B9).
              addLabel: context.l10n.addAsNewBrand,
              onAdd: (v) => _addTo(OptionKind.brands, v, 'brand'),
            ),
            // One sideways row, not a pop-up list.
            Text(
              context.l10n.category,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ChoiceRow<String>(
              key: const Key('product-category'),
              values: _categories,
              selected: _category.isEmpty ? null : _category,
              labelOf: (c) => c,
              keyOf: (c) => Key('category-$c'),
              onPicked: (c) {
                setState(() => _category = c);
                _recompute();
              },
              // "+ New" at the end of the row: asks, checks it is not close
              // to one the shop has, files it on the list and picks it.
              addKey: const Key('new-category'),
              onAdd: (v) async {
                await _settingsRepo?.addOption(OptionKind.categories, v);
                if (!mounted) return;
                setState(() => _category = v);
                _recompute();
              },
            ),
            if (errors['category'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  errors['category']!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 10),
            _field('variant', context.l10n.variantFits, errors),
            _modelsField(),
            _field('colour', context.l10n.colour, errors),
            PickRow(
              typed: _c['colour']!.text,
              keyPrefix: 'colour',
              values: _shopSettings.list(OptionKind.colours).sorted,
              onPicked: (v) {
                _c['colour']!.text = v;
                _recompute();
              },
              addLabel: context.l10n.addAsNewColour,
              onAdd: (v) => _addTo(OptionKind.colours, v, 'colour'),
            ),
            _field('sku', 'SKU', errors, help: context.l10n.skuHelp),
            _field('supplier', context.l10n.supplier, errors),
            PickRow(
              typed: _c['supplier']!.text,
              keyPrefix: 'supplier',
              values: _shopSettings.list(OptionKind.suppliers).sorted,
              addLabel: (v) => context.l10n.addNamed('"$v"'),
              onNew: () => _addSupplier(''),
              onAdd: _addSupplier,
              onPicked: (v) {
                _c['supplier']!.text = v;
                // The number saved for them, so it is not typed twice.
                _c['supplierPhone']!.text = _phoneOf(v);
                _recompute();
              },
            ),
            // Their WhatsApp number: what lets "we are low" go to them in one
            // tap. Asked once per supplier, kept in Settings.
            if (_c['supplier']!.text.trim().isNotEmpty)
              _field('supplierPhone', context.l10n.supplierPhoneLabel, {
                ...errors,
                'supplierPhone': ?_phoneError,
              }, help: context.l10n.supplierPhoneHelp),
          ]),
          _Section(context.l10n.pricing, [
            // Cost and profit only for those allowed to see them (Settings >
            // Staff can see cost and profit); a hidden cost is kept as it was.
            if (canSeeMargins(context))
              _field(
                'costPrice',
                context.l10n.costPrice,
                errors,
                keyboard: TextInputType.number,
              ),
            _field(
              'sellingPrice',
              context.l10n.sellingPrice,
              errors,
              keyboard: TextInputType.number,
              required: true,
            ),
            _field(
              'mrp',
              context.l10n.printedMaximumMrp,
              errors,
              keyboard: TextInputType.number,
            ),
            if (canSeeMargins(context))
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    context.l10n.profitPerUnitNamed(
                      formatIndianNumber(product.unitProfit),
                    ),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: product.soldAtALoss
                          ? Theme.of(context).colorScheme.error
                          : null,
                    ),
                  ),
                ),
              ),
          ]),
          _Section(context.l10n.productStockSection, [
            // A new product's first count is typed here, once. It is stored
            // as the first delivery ("Opening stock"), never as a bare number,
            // so the history still says where the stock started.
            if (widget.existing == null)
              _field(
                'openingStock',
                context.l10n.openingStockLabel,
                errors,
                keyboard: TextInputType.number,
                help: context.l10n.openingStockHelp,
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: HelpTitle(
                  text: context.l10n.onShelfNowCount(
                    '${widget.existing!.stockCount}',
                  ),
                  help: context.l10n.onShelfHelp,
                  style: Theme.of(context).textTheme.bodyMedium,
                  size: 20,
                  beside: true,
                ),
              ),
          ]),
          _Section(context.l10n.whenToReorder, [
            _field(
              'reorderLevel',
              context.l10n.reorderLevel,
              errors,
              keyboard: TextInputType.number,
              // Nothing invents a threshold: an alert nobody chose is an
              // alert nobody trusts.
              help: context.l10n.reorderLevelHelp,
            ),
            _field(
              'reorderQuantity',
              context.l10n.reorderQuantityLabel,
              errors,
              keyboard: TextInputType.number,
              help: context.l10n.reorderQuantityHelp,
            ),
          ]),
          _Section(context.l10n.photo, [
            // Real photos from the camera or gallery; the first is the main
            // one. (The old button only added an empty "Main photo" chip.)
            PhotoStrip(
              keyPrefix: 'product-photo',
              photos: _photos,
              onAdd: (url) async {
                setState(() => _photos.add(url));
                _recompute();
              },
              onRemove: (url) {
                setState(() => _photos.remove(url));
                _recompute();
              },
            ),
            const SizedBox(height: 8),
            _field('notes', context.l10n.notes, errors, lines: 3),
          ]),
          if (_result.hasWarnings) PlainNotes(_result.warnings.values),
        ],
      ),
      bottomNavigationBar: BarSafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: BusyButton(
            busy: _saving,
            onPressed: _save,
            label: context.l10n.save,
          ),
        ),
      ),
    );
    return guardClose(wholeForm, onClose: _discard);
  }

  /// The opening count as the first delivery. On a slow line the new
  /// product may not have reached the server yet when the count is read
  /// there ([NoSuchProduct]); it is tried again a moment later. Any other
  /// failure, or a second miss, is said, never thrown: the product itself is
  /// saved, and Receive on its page adds the count (bug review 2).
  Future<bool> _addOpening(
    ProductRepository repo,
    String id,
    StockMovement movement,
  ) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final result = await repo.move(id, movement);
        return result.allowed;
      } on NoSuchProduct {
        await Future<void>.delayed(const Duration(seconds: 2));
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  SettingsRepository? get _settingsRepo {
    try {
      return context.read<SettingsRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// Saves [v] to the shop's list and puts it in the box (fix prompt 108, B9).
  Future<void> _addTo(OptionKind kind, String v, String field) async {
    await _settingsRepo?.addOption(kind, v);
    if (!mounted) return;
    _c[field]!.text = v;
    _recompute();
  }

  /// A new supplier, in the one form for it: their number comes too.
  Future<void> _addSupplier(String typed) async {
    final name = await addContactPerson(
      context,
      ContactKind.supplier,
      settings: _settingsRepo,
      typed: typed,
    );
    if (name == null || !mounted) return;
    _c['supplier']!.text = name;
    _c['supplierPhone']!.text = _phoneOf(name);
    _recompute();
  }

  /// The number saved for [supplier]. Read, not watched: asked while the form
  /// opens and on a tap, where watching is refused (B-1).
  String _phoneOf(String supplier) =>
      context.read<SettingsRepository>().settings.supplierPhone(supplier);

  ShopSettings get _shopSettings =>
      context.watch<SettingsRepository>().settings;

  /// The shop's own list, plus whatever this record already carries.
  ///
  /// A category typed in by an older build, or one an admin has since removed,
  /// must not vanish from the dropdown when somebody opens the form to change
  /// a price — a dropdown whose value is not among its items throws.
  List<String> get _categories {
    final list = _shopSettings.list(OptionKind.categories);
    final existing = _category.trim();
    return [
      ...list.sorted,
      if (existing.isNotEmpty && !list.contains(existing)) existing,
    ];
  }

  /// The phone models it fits: a space after each one makes the comma
  /// (compatible_models.dart). No suggestions or autocorrect: model codes
  /// are not words, and a keyboard that "fixes" T12 into "Tie" is worse
  /// than none.
  Widget _modelsField() => Semantics(
    container: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HelpAbove(
        title: context.l10n.compatibleModels,
        body: context.l10n.compatibleModelsHelp,
        child: BigBox(
          controller: _c['compatibleModels']!,
          child: TextField(
            key: const Key('product-compatibleModels'),
            controller: _c['compatibleModels'],
            textInputAction: TextInputAction.next,
            autocorrect: false,
            enableSuggestions: false,
            inputFormatters: [modelListInput()],
            decoration: InputDecoration(
              prefixIcon: boxIcon(const Icon(SolarIconsOutline.smartphone)),
              label: FieldLabel(context.l10n.compatibleModels),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _field(
    String key,
    String label,
    Map<String, String> errors, {
    TextInputType? keyboard,
    int lines = 1,
    String? help,
    bool required = false,
  }) => Semantics(
    // Each box its own node, reported where it is drawn (report 2 #14).
    container: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CountAbove(
        box: _c[key]!,
        most: maxDigitsFor(key),
        help: help,
        name: label,
        child: NextWhenFull(
          digits: maxDigitsFor(key),
          controller: _c[key]!,
          child: BigBox(
            controller: _c[key]!,
            lines: lines,
            child: TextField(
              textInputAction: lines == 1
                  ? TextInputAction.next
                  : TextInputAction.newline,
              key: Key('product-$key'),
              controller: _c[key],
              keyboardType: keyboardFor(key) ?? keyboard,
              textCapitalization: capitalizationFor(key),
              maxLines: lines,
              // The app-wide typing rule for this kind of box (input_rules.dart).
              inputFormatters: inputRuleFor(key),
              maxLength: maxDigitsFor(key),
              buildCounter: noCounter,
              decoration: InputDecoration(
                // The same icon as on the record page.
                // A product's name is a thing, not a person (report 2 #29).
                prefixIcon: boxIcon(
                  key == 'name'
                      ? const Icon(SolarIconsOutline.boxMinimalistic)
                      : fieldIcon(key) == null
                      ? null
                      : Icon(fieldIcon(key)),
                ),
                label: FieldLabel(label, required: required),
                errorText: errors[key],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

const List<String> _fields = [
  'name',
  'brand',
  'variant',
  'compatibleModels',
  'colour',
  'sku',
  'supplier',
  'costPrice',
  'sellingPrice',
  'mrp',
  'reorderLevel',
  'reorderQuantity',
  'openingStock',
  'supplierPhone',
  'notes',
];

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [FormSection(title), ...children],
  );
}
