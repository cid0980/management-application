import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/nav.dart';
import '../../../data/customer_repository.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/firestore_errors.dart' show plainError;
import '../../../data/photo_uploader.dart';
import '../../../data/product_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/assistant/talk/buy_phone_talk.dart';
import '../../../domain/assistant/talk/form_talk.dart';
import '../../../domain/assistant/talk/heard.dart';
import '../../../domain/assistant/talk/phone_reader.dart';
import '../../../domain/assistant/talk/shop_answers.dart';
import '../../../domain/assistant/talk/word_help.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/condition_grade.dart' show isApple;
import '../../../domain/inventory/purchase_draft.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/products/compatible_models.dart' show phonesIn;
import '../../../domain/search/global_search.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/service/intake_condition.dart'
    show kIntakeDead, kIntakeWorks;
import '../../../domain/settings/shop_settings.dart';
import '../../../domain/shops/permissions.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/green_white.dart';
import '../../theme/shop_icons.dart';
import '../../widgets/assistant/assistant_sheet.dart' show AssistantMark;
import '../../widgets/imei_scan.dart';
import '../../widgets/margins.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/page_top.dart';
import '../../widgets/pay_tiles.dart' show kPayIcons;
import '../../widgets/photo_strip.dart';
import '../../widgets/shop_ui.dart' show SearchMemory;
import '../../widgets/shots_camera.dart';
import '../search/search_screen.dart' show SearchHitTile, SearchResults;
import '../second_hand/second_hand_form_sheet.dart'
    show openPurchaseSheet, purchaseDraftsTick;
import 'chat_words.dart';

/// THE ASSISTANT'S CHAT (look V2, owner, 30 December 2026)
///
/// Typed for now; speaking comes next. It fills the Buy phone form one
/// question at a time (`form_talk.dart`), takes the photos, answers "how
/// many mobiles today" and searches the shop. Nothing is sent to any
/// service: every answer comes from rules and the shop's own records.
///
/// The form itself does the saving: when nothing is left to ask, it opens
/// filled in for the signature, so every check it makes is still made. Left
/// half way, what was said is kept as a Buy phone draft on Mobiles.
class AssistantChat extends StatefulWidget {
  const AssistantChat({super.key});

  @override
  State<AssistantChat> createState() => _AssistantChatState();
}

/// One line of the chat: what the person said, or what the assistant did.
class _Line {
  const _Line.me(this.text)
    : mine = true,
      took = const [],
      changed = const {},
      body = null;
  const _Line.it(
    this.text, {
    this.took = const [],
    this.changed = const {},
    this.body,
  }) : mine = false;

  final bool mine;
  final String text;

  /// Facts just put in, and what stood there before.
  final List<Heard> took;
  final Map<String, String> changed;

  /// An answer's own rows.
  final WidgetBuilder? body;
}

class _AssistantChatState extends State<AssistantChat> {
  final _box = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _lines = <_Line>[];

  FormTalk? _talk;
  TalkTurn? _turn;

  /// "Find" was said, and not what.
  bool _finding = false;

  /// What was searched for last, to buy one.
  String _foundPhone = '';

  /// The photos of the question being asked, a place each.
  List<String> _shots = [];

  /// Taken at the start: the page is already gone when it is needed.
  DraftStore? _drafts;
  WordHelp? _help;

  @override
  void initState() {
    super.initState();
    _drafts = _maybe<DraftStore>();
    _box.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    unawaited(_keep());
    _box.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  T? _maybe<T>() {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  ShopSettings get _settings =>
      _maybe<SettingsRepository>()?.settings ?? ShopSettings.initial();

  /// A purchase left half way stays, as the form's own do.
  Future<void> _keep() async {
    final talk = _talk;
    final drafts = _drafts;
    if (talk == null || drafts == null || talk.have.isEmpty) return;
    _talk = null;
    await drafts.write(newPurchaseDraftKey(DateTime.now()), talk.draft);
    purchaseDraftsTick.value++;
  }

  // What was said ------------------------------------------------------------

  void _send([String? words, String? shown]) {
    final text = (words ?? _box.text).trim();
    if (text.isEmpty) return;
    if (words == null) _box.clear();
    setState(() {
      _lines.add(_Line.me(shown ?? text));
      _hear(text);
    });
    _down();
  }

  void _hear(String text) {
    final talk = _talk;
    if (talk != null) {
      final asked = readQuestion(text, strict: true);
      if (asked != null) {
        _answer(asked);
        return _askAgain();
      }
      final find = readSearch(text, strict: true);
      if (find != null && find.isNotEmpty) {
        _search(find);
        return _askAgain();
      }
      return _show(talk.hear(text));
    }
    if (_finding) {
      _finding = false;
      return _search(searchWords(text));
    }
    if (readQuestion(text) case final asked?) return _answer(asked);
    if (readSearch(text) case final find?) return _search(find);

    final reader = _buyForm();
    final facts = reader.read(text, const {});
    const says = {'ram', 'rom', 'cameIn', 'purchasePrice', 'paidNow', 'imei'};
    if (readBuy(text) || facts.any((h) => says.contains(h.field))) {
      return _startBuying(text);
    }
    // Only a name: looked for, and offered to buy.
    final words = searchWords(text);
    final phone = facts.any((h) => h.field == 'brand' || h.field == 'model');
    if (words.isNotEmpty && (phone || _find(words).isNotEmpty)) {
      return _search(words, buy: phone ? text : '');
    }
    _lines.add(_Line.it(context.l10n.chatNotKnown, body: _canDo));
  }

  void _askAgain() {
    final turn = _turn;
    if (turn != null) _lines.add(_Line.it(chatSays(context, turn)));
  }

  // Buying a phone -------------------------------------------------------------

  BuyPhoneTalk _buyForm() => BuyPhoneTalk(
    settings: _settings,
    stock: _maybe<SecondHandRepository>()?.devices ?? const [],
    repairs: _maybe<ServiceRepository>()?.orders ?? const [],
    customers: _maybe<CustomerRepository>()?.customers ?? const [],
  );

  void _startBuying(String text) {
    if (!canDo(context, Perm.phoneBuy, listen: false)) {
      _lines.add(_Line.it(context.l10n.permNotForYou));
      return;
    }
    final form = _buyForm();
    final talk = _talk = FormTalk(form);
    final first = talk.start();
    _show(form.read(text, const {}).isEmpty ? first : talk.hear(text));
  }

  void _show(TalkTurn turn) {
    _turn = turn;
    final wanted = switch (turn.field) {
      _ when !_photo(turn) => 0,
      kPhonePhotos => kPhotoSlots.length,
      kIdPhotos => 2,
      _ => 1,
    };
    final had = splitPhotos(_talk?.have[turn.field]);
    _shots = [for (var i = 0; i < wanted; i++) i < had.length ? had[i] : ''];
    // In the form's own order: the brand first, then the model.
    final order = [
      for (final f in _talk?.form.fields(_talk!.have) ?? const <TalkField>[])
        f.key,
    ];
    int place(Heard h) {
      final at = order.indexOf(h.field);
      return at < 0 ? order.length : at;
    }

    final took = [
      for (final h in turn.took)
        if (chatShows(h.field)) h,
    ]..sort((a, b) => place(a).compareTo(place(b)));
    _lines.add(
      _Line.it(chatSays(context, turn), took: took, changed: turn.changed),
    );
  }

  /// Whether this turn asks for photos.
  bool _photo(TalkTurn turn) =>
      (turn.say == Say.ask || turn.say == Say.notClear) &&
      const {kPhonePhotos, kSellerPhoto, kIdPhotos}.contains(turn.field);

  void _photosDone() {
    final talk = _talk;
    final field = _turn?.field;
    if (talk == null || field == null) return;
    setState(() {
      _lines.add(_Line.me(context.l10n.chatPhotosDone));
      _show(talk.photos(field, _shots));
    });
    _down();
  }

  Future<void> _scan(String field) async {
    if (field == 'serial') {
      final serial = await scanSerial(
        context,
        apple: isApple(_talk?.have['brand']),
      );
      if (serial != null && mounted) _send(serial);
      return;
    }
    final pair = await scanImeiPair(context);
    if (pair == null || !mounted) return;
    _send([pair.$1, ?pair.$2].join(' '), [pair.$1, ?pair.$2].join('\n'));
  }

  Future<void> _sellerShot() async {
    final photos = _maybe<PhotoUploader>();
    if (photos == null) return;
    final label = context.l10n.photoSeller;
    void took(String url) {
      if (mounted) setState(() => _shots = [url]);
    }

    try {
      int? opened;
      if (photos.shootsInARow) {
        // The live person, never a picture out of the gallery.
        opened = await shootAndSend(
          context,
          photos,
          labels: [label],
          guides: const [ShotGuide.face],
          liveOnly: const {0},
          onEach: (_, url) => took(url),
        );
      }
      // The app's own camera did not open: the phone's.
      if (opened == null) {
        final url = await photos.pickAndUpload(camera: true);
        if (url != null) took(url);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ruleText(context, plainError(e)))));
      return;
    }
    if (mounted && _shots.first.isNotEmpty) _photosDone();
  }

  /// Opens the form, filled in, for the signature and Save.
  Future<void> _openForm() async {
    final talk = _talk;
    final drafts = _drafts;
    if (talk == null || drafts == null) return;
    final key = newPurchaseDraftKey(DateTime.now());
    // From here the form keeps it: closed half way it is a draft.
    _talk = null;
    await drafts.write(key, talk.draft);
    if (!mounted) return;
    final saved = await openPurchaseSheet(context, draft: key);
    if (!mounted) return;
    setState(() {
      _turn = null;
      _lines.add(
        _Line.it(
          saved == null
              ? context.l10n.buyDraftKept
              : context.l10n.chatSaved(saved.title),
          body: _canDo,
        ),
      );
    });
    _down();
  }

  // Questions about the shop -------------------------------------------------

  void _answer(ShopQuestion asked) {
    final l = context.l10n;
    final now = DateTime.now();
    final day = asked.day(now);
    if (asked.about == AskAbout.repairs) {
      final d = RepairDay(_maybe<ServiceRepository>()?.orders ?? const [], day);
      _lines.add(
        _Line.it(
          asked.yesterday ? l.chatRepairsY : l.chatRepairsToday,
          body: (_) => _RepairsAnswer(d, today: !asked.yesterday),
        ),
      );
      return;
    }
    final stock = _maybe<SecondHandRepository>()?.devices ?? const [];
    final sold = asked.about == AskAbout.phonesSold;
    final rows = sold ? phonesSoldOn(stock, day) : phonesInOn(stock, day);
    final n = '${rows.length}';
    // What was paid is for those who may see it.
    final costs = !sold && canDo(context, Perm.seeCosts, listen: false);
    final sum = rows.fold<num>(0, (t, d) => t + d.purchasePrice);
    _lines.add(
      _Line.it(
        [
          switch ((sold, asked.yesterday)) {
            (false, false) => l.chatPhonesIn(n),
            (false, true) => l.chatPhonesInY(n),
            (true, false) => l.chatPhonesSold(n),
            (true, true) => l.chatPhonesSoldY(n),
          },
          if (costs && rows.isNotEmpty) l.chatPaidSum(rupees(sum)),
        ].join(' '),
        body: (_) => _PhonesAnswer(rows, sold: sold, costs: costs),
      ),
    );
  }

  // Finding something ----------------------------------------------------------

  List<SearchGroup> _find(String words) => searchEverything(
    words,
    orders: _maybe<ServiceRepository>()?.orders ?? const [],
    devices: _maybe<SecondHandRepository>()?.devices ?? const [],
    sales: _maybe<SalesRepository>()?.sales ?? const [],
    customers: _maybe<CustomerRepository>()?.customers ?? const [],
    products: _maybe<ProductRepository>()?.products ?? const [],
    enquiries: _maybe<EnquiryRepository>()?.enquiries ?? const [],
    limit: 4,
  );

  /// Mobiles first, then the products that fit, then the rest: it is a phone
  /// that is asked for at the counter.
  static const _order = [
    HitKind.phone,
    HitKind.product,
    HitKind.repair,
    HitKind.bill,
    HitKind.customer,
    HitKind.enquiry,
  ];

  void _search(String words, {String buy = ''}) {
    final l = context.l10n;
    if (words.isEmpty) {
      _finding = true;
      _lines.add(_Line.it(l.chatFindWhat));
      return;
    }
    // "samsug a15": the right spelling, when the wrong one finds nothing.
    var asked = words;
    var groups = _find(asked);
    if (groups.isEmpty) {
      final facts = _buyForm().read(words, const {});
      final right = [
        for (final f in const ['brand', 'model', 'colour'])
          ...facts.where((h) => h.field == f).map((h) => h.value),
      ].join(' ');
      if (right.isNotEmpty) {
        final again = _find(right);
        if (again.isNotEmpty) (asked, groups) = (right, again);
      }
    }
    groups = [
      ...groups,
    ]..sort((a, b) => _order.indexOf(a.kind).compareTo(_order.indexOf(b.kind)));
    final n = groups.fold(0, (t, g) => t + g.total);
    _foundPhone = _talk == null ? buy : '';
    _lines.add(
      _Line.it(
        n == 0 ? l.chatFoundNone(asked) : l.chatFound('$n', asked),
        body: (context) => _SearchAnswer(
          groups,
          query: asked,
          onAll: () {
            SearchMemory.write('global', asked);
            openPage(context, '/search');
          },
        ),
      ),
    );
  }

  // The page --------------------------------------------------------------------

  void _down() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  });

  /// What it can do, each a button.
  Widget _canDo(BuildContext context) {
    final l = context.l10n;
    return _Pills([
      if (canDo(context, Perm.phoneBuy))
        (
          'buy',
          SolarIconsOutline.handMoney,
          l.chatBuy,
          () => _send('buy a phone', l.chatBuy),
        ),
      (
        'phones',
        SolarIconsOutline.smartphone,
        l.chatPhonesToday,
        () => _send('how many mobiles came in today', l.chatPhonesToday),
      ),
      (
        'repairs',
        SolarIconsOutline.sledgehammer,
        l.chatRepairsToday,
        () => _send('how many repairs today', l.chatRepairsToday),
      ),
      (
        'find',
        SolarIconsOutline.magnifier,
        l.chatFind,
        () => _send('find', l.chatFind),
      ),
    ]);
  }

  /// The buttons under the last thing asked.
  List<Widget> _buttons(BuildContext context) {
    final l = context.l10n;
    final turn = _turn;
    if (_talk == null || turn == null) {
      return [
        if (_foundPhone.isNotEmpty && canDo(context, Perm.phoneBuy))
          WideButton(
            key: const Key('chat-buy-this'),
            icon: SolarIconsOutline.handMoney,
            label: l.chatBuyThis(_foundPhone),
            onPressed: () {
              final phone = _foundPhone;
              _foundPhone = '';
              setState(() {
                _lines.add(_Line.me(l.chatBuyThis(phone)));
                _startBuying(phone);
              });
              _down();
            },
          ),
      ];
    }
    final skip = (
      'skip',
      SolarIconsOutline.altArrowRight,
      l.tourSkip,
      () => _send('skip', l.tourSkip),
    );
    final yesNo = _Pills([
      (
        'yes',
        SolarIconsOutline.checkCircle,
        l.answerYes,
        () => _send('yes', l.answerYes),
      ),
      (
        'no',
        SolarIconsOutline.closeCircle,
        l.answerNo,
        () => _send('no', l.answerNo),
      ),
    ]);
    switch (turn.say) {
      case Say.didYouMean || Say.samePhone:
        return [
          if (turn.phone case final phone?)
            _Facts([
              for (final e in phone.facts.entries)
                if (chatShows(e.key)) Heard(e.key, e.value),
            ]),
          yesNo,
        ];
      case Say.sameCustomer:
        return [
          _Facts([
            Heard('sellerPhone', turn.person!.phone),
            if (turn.person!.address.isNotEmpty)
              Heard('sellerAddress', turn.person!.address),
          ]),
          yesNo,
        ];
      case Say.ready:
        return [
          _Facts([
            for (final f in _talk!.form.fields(_talk!.have))
              if (_talk!.have[f.key] case final v? when v.isNotEmpty)
                Heard(f.key, v),
            for (final e in _talk!.have.entries)
              if (e.key.startsWith(kCheckField) || e.key.startsWith(kCostField))
                Heard(e.key, e.value),
          ], onChange: _change),
          const SizedBox(height: 10),
          WideButton(
            key: const Key('chat-open-form'),
            filled: true,
            icon: SolarIconsOutline.pen2,
            label: l.chatOpenForm,
            onPressed: _openForm,
          ),
        ];
      case Say.ask || Say.notClear || Say.problem:
        break;
    }
    if (_photo(turn)) return _photoButtons(context, turn);
    final field = turn.field;
    if (field == kSendToRepair) return [yesNo];
    final offer = turn.suggestion;
    return [
      if (field == 'imei' || field == 'imei2' || field == 'serial') ...[
        WideButton(
          key: const Key('chat-scan'),
          filled: true,
          icon: ShopIcons.scan,
          label: field == 'serial' ? l.serialScanTitle : l.imeiScanTitle,
          onPressed: () => _scan(field),
        ),
        const SizedBox(height: 8),
      ],
      _Pills([
        if (offer != null)
          (
            'offer',
            SolarIconsOutline.tagPrice,
            rupees(offer),
            () => _send('$offer', rupees(offer)),
          ),
        // As many as fit a glance; any other size can be typed.
        for (final c in turn.choices.take(6))
          (
            'pick-$c',
            kPayIcons[c] ??
                switch (c) {
                  kIntakeWorks || kFull => SolarIconsOutline.checkCircle,
                  kIntakeDead => SolarIconsOutline.closeCircle,
                  _ => chatIcon(field),
                },
            chatValue(context, field, c),
            () => _send(c, chatValue(context, field, c)),
          ),
        if (field == 'paidNow')
          (
            'pick-0',
            SolarIconsOutline.clockCircle,
            l.chatPaidNone,
            () => _send('0', l.chatPaidNone),
          ),
        if (turn.canSkip) skip,
      ]),
    ];
  }

  List<Widget> _photoButtons(BuildContext context, TalkTurn turn) {
    final l = context.l10n;
    final skip = WideButton(
      key: const Key('chat-skip'),
      icon: SolarIconsOutline.altArrowRight,
      label: l.tourSkip,
      onPressed: () => _send('skip', l.tourSkip),
    );
    if (turn.field == kSellerPhoto) {
      return [
        WideButton(
          key: const Key('chat-seller-photo'),
          filled: true,
          icon: SolarIconsOutline.camera,
          label: l.photoTake,
          onPressed: _sellerShot,
        ),
        const SizedBox(height: 8),
        skip,
      ];
    }
    final card = turn.field == kIdPhotos;
    final names = card
        ? [('front', l.photoIdFront), ('back', l.photoIdBack)]
        : [
            ('front', l.photoSlotFront),
            ('back', l.photoSlotBack),
            ('left', l.photoSlotLeft),
            ('right', l.photoSlotRight),
            ('topBottom', l.photoSlotTopBottom),
            ('extra', l.photoSlotExtra),
          ];
    Future<void> put(int i, String url) async {
      if (mounted) setState(() => _shots[i] = url);
    }

    return [
      PhotoStrip(
        keyPrefix: card ? 'chat-id' : 'chat-photo',
        title: chatLabel(context, turn.field),
        slots: _shots.length,
        photos: _shots,
        named: [
          for (final (i, (name, label)) in names.indexed)
            NamedPhoto(
              name: name,
              label: label,
              url: _shots[i],
              onAdd: (url) => put(i, url),
            ),
        ],
        onAdd: (url) async {
          final free = _shots.indexOf('');
          if (free >= 0) await put(free, url);
        },
        onRemove: (url) => setState(() => _shots[_shots.indexOf(url)] = ''),
      ),
      if (_shots.any((s) => s.isNotEmpty))
        WideButton(
          key: const Key('chat-photos-done'),
          filled: true,
          icon: SolarIconsOutline.checkCircle,
          label: l.chatPhotosDone,
          onPressed: _photosDone,
        )
      else
        skip,
    ];
  }

  void _change(String field) {
    final talk = _talk;
    if (talk == null) return;
    // The engine's own name for it: the longest is the one no other has.
    final names = [
      for (final f in talk.form.fields(talk.have))
        if (f.key == field) ...f.words,
    ]..sort((a, b) => b.length.compareTo(a.length));
    if (names.isEmpty) return;
    _send(
      'change ${names.first}',
      context.l10n.chatChange(chatLabel(context, field)),
    );
  }

  bool _canChange(String field) =>
      _talk?.form
          .fields(_talk!.have)
          .any((f) => f.key == field && f.words.isNotEmpty) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final last = _lines.length - 1;
    final rows = <Widget>[
      if (_lines.isEmpty)
        _Bubble(child: _Said(l.chatHello, under: [_canDo(context)])),
      for (final (i, line) in _lines.indexed)
        if (line.mine)
          _Mine(line.text)
        else
          _Bubble(
            child: _Said(
              line.text,
              above: line.took.isEmpty
                  ? null
                  : _Facts(
                      line.took,
                      title: l.chatGotIt,
                      was: line.changed,
                      canChange: i == last ? _canChange : null,
                      onChange: i == last ? _change : null,
                    ),
              under: [
                if (line.body case final body?) body(context),
                if (i == last) ..._buttons(context),
              ],
            ),
          ),
    ];
    return Column(
      children: [
        Expanded(
          // From the top while it is short, from the newest once it is not.
          child: Align(
            alignment: Alignment.topCenter,
            child: ListView(
              key: const Key('chat-lines'),
              shrinkWrap: true,
              controller: _scroll,
              reverse: true,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              children: rows.reversed.toList(),
            ),
          ),
        ),
        _Offers(
          (_help ??= WordHelp(
            _buyForm().memory.lists,
            phones: [
              for (final p in _maybe<ProductRepository>()?.products ?? const [])
                ...phonesIn(p.compatibleModels),
            ],
          )).offers(_box.text),
          onPick: (o) {
            _box.value = TextEditingValue(
              text: o.text,
              selection: TextSelection.collapsed(offset: o.text.length),
            );
            _focus.requestFocus();
          },
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: _TypingBox(
                    controller: _box,
                    focusNode: _focus,
                    hint: l.chatOpen,
                    onSend: _send,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox.square(
                  dimension: 50,
                  child: IconButton.filled(
                    key: const Key('chat-send'),
                    tooltip: l.send,
                    style: IconButton.styleFrom(
                      backgroundColor: GreenWhite.green,
                      foregroundColor: GreenWhite.onGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _send,
                    icon: const Icon(SolarIconsOutline.plain, size: 22),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The box to type in, as high as the send button beside it and with the
/// line of the app's search box.
class _TypingBox extends StatelessWidget {
  const _TypingBox({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    const words = TextStyle(fontSize: 14, color: GreenWhite.ink);
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => Container(
        constraints: const BoxConstraints(minHeight: 50),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: GreenWhite.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: GreenWhite.green,
            width: focusNode.hasFocus ? 2.5 : 1.5,
          ),
        ),
        child: child,
      ),
      child: TextField(
        key: const Key('chat-box'),
        controller: controller,
        focusNode: focusNode,
        textInputAction: TextInputAction.send,
        // The keyboard stays up for the next answer.
        onEditingComplete: () {},
        onSubmitted: (_) => onSend(),
        cursorColor: GreenWhite.green,
        style: words,
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 1,
          hintStyle: words.copyWith(color: GreenWhite.inkMuted),
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}

/// What the person said: black, at the right.
class _Mine extends StatelessWidget {
  const _Mine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Container(
      margin: const EdgeInsetsDirectional.only(start: 56, bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: GreenWhite.night,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(16),
          topEnd: Radius.circular(16),
          bottomStart: Radius.circular(16),
          bottomEnd: Radius.circular(4),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: GreenWhite.onNight),
      ),
    ),
  );
}

/// The assistant's side: its mark, and what it says beside it.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AssistantMark(size: 30),
        const SizedBox(width: 10),
        Expanded(child: child),
      ],
    ),
  );
}

class _Said extends StatelessWidget {
  const _Said(this.text, {this.above, this.under = const []});

  final String text;
  final Widget? above;
  final List<Widget> under;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (above case final above?) ...[above, const SizedBox(height: 10)],
      Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            height: 1.4,
            color: GreenWhite.ink,
          ),
        ),
      ),
      for (final (i, w) in under.indexed) ...[
        if (i == 0) const SizedBox(height: 10),
        w,
      ],
    ],
  );
}

/// What was put in: an icon, its name and the value, a line each. With
/// [onChange] each has the pen.
class _Facts extends StatelessWidget {
  const _Facts(
    this.facts, {
    this.title = '',
    this.was = const {},
    this.canChange,
    this.onChange,
  });

  final List<Heard> facts;
  final String title;
  final Map<String, String> was;
  final bool Function(String field)? canChange;
  final void Function(String field)? onChange;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: GreenWhite.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: GreenWhite.edge),
    ),
    padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: Text(title, style: kRowName),
          ),
        for (final h in facts) _row(context, h),
      ],
    ),
  );

  Widget _row(BuildContext context, Heard h) {
    final old = was[h.field] ?? '';
    final change = onChange;
    final canTap = change != null && (canChange?.call(h.field) ?? true);
    return InkWell(
      key: Key('chat-fact-${h.field}'),
      borderRadius: BorderRadius.circular(10),
      onTap: canTap ? () => change(h.field) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Icon(chatIcon(h.field), size: 18, color: GreenWhite.greenInk),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Text(
                [
                  chatLabel(context, h.field),
                  if (old.isNotEmpty)
                    context.l10n.chatWas(chatValue(context, h.field, old)),
                ].join(' · '),
                style: kRowSmall,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              // A number is read in one line; a name or an address may wrap.
              child: RegExp(r'^\w{8,20}$').hasMatch(h.value)
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(h.value, style: kRowPrice),
                    )
                  : Text(
                      chatValue(context, h.field, h.value),
                      textAlign: TextAlign.end,
                      style: kRowPrice,
                    ),
            ),
            SizedBox(
              width: 28,
              child: canTap
                  ? const Icon(
                      SolarIconsOutline.pen,
                      size: 16,
                      color: GreenWhite.greenInk,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

typedef _Pill = (String key, IconData icon, String label, VoidCallback onTap);

/// Answers to tap, side by side.
class _Pills extends StatelessWidget {
  const _Pills(this.pills);

  final List<_Pill> pills;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (key, icon, label, onTap) in pills)
        OutlinedButton.icon(
          key: Key('chat-$key'),
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 42),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          icon: Icon(icon, size: 18),
          label: Text(label, maxLines: 1),
        ),
    ],
  );
}

/// The words offered while typing, in a row over the box.
class _Offers extends StatelessWidget {
  const _Offers(this.offers, {required this.onPick});

  final List<WordOffer> offers;
  final void Function(WordOffer) onPick;

  @override
  Widget build(BuildContext context) => offers.isEmpty
      ? const SizedBox.shrink()
      : SizedBox(
          height: 42,
          child: ListView.separated(
            key: const Key('chat-offers'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
            itemCount: offers.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => BoxAction(
              key: Key('chat-offer-$i'),
              label: offers[i].word,
              onPressed: () => onPick(offers[i]),
            ),
          ),
        );
}

/// A line of an answer: a phone or a repair, opened with a tap.
class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.icon,
    required this.title,
    required this.line,
    required this.end,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String line;
  final String end;
  final String route;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: kRowLine,
    child: InkWell(
      onTap: () => openPage(context, route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: GreenWhite.greenInk),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kRowName,
                  ),
                  if (line.isNotEmpty)
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kRowSmall,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Text(end, textAlign: TextAlign.end, style: kRowPrice),
            ),
          ],
        ),
      ),
    ),
  );
}

/// How many lines an answer shows before "Open Mobiles".
const _kAnswerRows = 5;

class _PhonesAnswer extends StatelessWidget {
  const _PhonesAnswer(this.phones, {required this.sold, required this.costs});

  final List<SecondHandDevice> phones;
  final bool sold;
  final bool costs;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final d in phones.take(_kAnswerRows))
          _AnswerRow(
            icon: SolarIconsOutline.smartphone,
            title: [d.brand, d.model].where((p) => p.isNotEmpty).join(' '),
            line: [
              if (d.memory.isNotEmpty) d.memory,
              if (!sold && d.sellerName.isNotEmpty) l.chatFrom(d.sellerName),
            ].join(' · '),
            end: sold
                ? rupees(d.soldPrice ?? 0)
                : costs
                ? rupees(d.purchasePrice)
                : '',
            route: '/inventory/second-hand/${d.id}',
          ),
        const SizedBox(height: 10),
        WideButton(
          key: const Key('chat-open-mobiles'),
          icon: SolarIconsOutline.smartphone,
          label: l.chatOpenMobiles,
          onPressed: () => openPage(context, '/inventory/second-hand'),
        ),
      ],
    );
  }
}

class _RepairsAnswer extends StatelessWidget {
  const _RepairsAnswer(this.day, {required this.today});

  final RepairDay day;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = <ServiceOrder>[
      ...day.cameIn,
      for (final o in day.handedOver)
        if (!day.cameIn.contains(o)) o,
    ];
    Widget count(int n, String word) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$n',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: GreenWhite.ink,
            ),
          ),
          Text(word, style: kRowSmall),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            count(day.cameIn.length, l.chatCameIn),
            // What stands ready is so now, not on that day.
            if (today) count(day.ready.length, l.chatReadyNow),
            count(day.handedOver.length, l.chatHandedOver),
          ],
        ),
        const SizedBox(height: 6),
        for (final o in rows.take(_kAnswerRows))
          _AnswerRow(
            icon: SolarIconsOutline.sledgehammer,
            title: o.device.isEmpty ? o.title : o.device,
            line: [
              ...o.complaints.take(1).map((c) => shopValue(context, c)),
              if (o.customerName.isNotEmpty) o.customerName,
            ].join(' · '),
            end: serviceStatusLabel(context, o.status),
            route: '/service/${o.id}',
          ),
        const SizedBox(height: 10),
        WideButton(
          key: const Key('chat-open-repairs'),
          icon: SolarIconsOutline.sledgehammer,
          label: l.chatOpenRepairs,
          onPressed: () => openPage(context, '/service'),
        ),
      ],
    );
  }
}

class _SearchAnswer extends StatelessWidget {
  const _SearchAnswer(this.groups, {required this.query, required this.onAll});

  final List<SearchGroup> groups;
  final String query;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups.take(3)) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: Text(
              '${SearchResults.kindLabel(l, g.kind)} · ${g.total}',
              style: kRowSmall,
            ),
          ),
          for (final h in g.hits) SearchHitTile(h, query: query, side: 0),
        ],
        // The Search page also asks the server for old records.
        WideButton(
          key: const Key('chat-open-search'),
          icon: SolarIconsOutline.magnifier,
          label: l.chatOpenSearch,
          onPressed: onAll,
        ),
      ],
    );
  }
}
