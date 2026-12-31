import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../app/nav.dart';
import '../../../data/chat_prefs.dart';
import '../../../data/customer_repository.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/expense_repository.dart';
import '../../../data/firestore_errors.dart' show plainError;
import '../../../data/photo_uploader.dart';
import '../../../data/listening/ear.dart';
import '../../../data/listening/listen_store.dart';
import '../../../data/product_repository.dart';
import '../../../data/reminders/voice.dart';
import '../../../data/sales_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../data/supplier_repository.dart';
import '../../../domain/assistant/shop_messages.dart' show peopleOwing;
import '../../../domain/assistant/talk/buy_phone_talk.dart';
import '../../../domain/assistant/talk/chat_sense.dart';
import '../../../domain/assistant/talk/expense_talk.dart';
import '../../../domain/assistant/talk/form_talk.dart';
import '../../../domain/assistant/talk/heard.dart';
import '../../../domain/assistant/talk/native_words.dart';
import '../../../domain/assistant/talk/phone_reader.dart';
import '../../../domain/assistant/talk/repair_talk.dart';
import '../../../domain/assistant/talk/said.dart' show plainWords;
import '../../../domain/assistant/talk/shop_answers.dart';
import '../../../domain/assistant/talk/word_help.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/common/money.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/customers/id_card_address.dart';
import '../../../domain/customers/id_proof.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/inventory/condition_grade.dart' show isApple;
import '../../../domain/inventory/purchase_draft.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/products/compatible_models.dart' show phonesIn;
import '../../../domain/reports/cash_book.dart';
import '../../../domain/reports/profit.dart';
import '../../../domain/reports/shop_report.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/search/global_search.dart';
import '../../../domain/service/order_state.dart';
import '../../../domain/service/repair_draft.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/service/intake_condition.dart'
    show kIntakeNoDisplay, kIntakeDead, kIntakeWorks;
import '../../../domain/settings/shop_settings.dart';
import '../../../domain/shops/permissions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/green_white.dart';
import '../../theme/shop_icons.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/customer_picker.dart' show NewCustomerForm, askIdCard;
import '../../widgets/assistant/assistant_sheet.dart' show AssistantMark;
import '../../widgets/imei_scan.dart';
import '../../widgets/margins.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/page_top.dart';
import '../../widgets/pay_tiles.dart' show kPayIcons;
import '../../widgets/photo_strip.dart';
import '../../widgets/shop_ui.dart' show SearchMemory;
import '../../widgets/shots_camera.dart';
import '../customers/customer_form_sheet.dart';
import '../enquiries/enquiry_form_sheet.dart';
import '../expenses/expense_form_sheet.dart';
import '../products/product_form_sheet.dart';
import '../sales/sale_form_sheet.dart';
import '../search/page_finder.dart';
import '../search/search_screen.dart' show SearchHitTile, SearchResults;
import '../second_hand/second_hand_form_sheet.dart'
    show
        PurchaseDeclaration,
        openPurchaseSheet,
        purchaseDraftsTick,
        purchaseTermsOf;
import '../service/service_form_sheet.dart'
    show openServiceSheet, repairDraftsTick;
import '../tasks/task_form_sheet.dart';
import 'chat_parts.dart';
import 'chat_words.dart';
import 'listen_languages.dart';

/// THE ASSISTANT'S CHAT (look V2, owner, 30 December 2026)
///
/// It fills the Buy phone, repair and expense forms one
/// question at a time (`form_talk.dart`), takes the photos, answers "how
/// many mobiles today" and searches the shop. Nothing is sent to any
/// service: every answer comes from rules and the shop's own records.
///
/// The seller signs here, and Save saves here (owner, 31 Dec 2026): the form
/// itself does it without being shown (`unseen_form.dart`), so every check it
/// makes is still made. Left half way, what was said is kept as that form's
/// draft.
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

/// Lines that have risen into place already.
final _arrived = Expando<bool>();

class _AssistantChatState extends State<AssistantChat> {
  final _box = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _lines = <_Line>[];

  FormTalk? _talk;

  /// Which form [_talk] fills.
  ChatForm _kind = ChatForm.buy;
  TalkTurn? _turn;

  /// "Find" was said, and not what.
  bool _finding = false;

  /// What was searched for last, to buy one.
  String _foundPhone = '';

  /// Said, and being thought about: the dots are up.
  VoidCallback? _pending;
  Timer? _thinking;

  /// The seller's ticks and signature, before Done.
  bool _agreed = false;
  bool _idSeen = false;
  String? _sign;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shopId = _maybe<AuthState>()?.shopId;
    _ear = _maybe<Ear>();
  }

  @override
  void dispose() {
    _thinking?.cancel();
    _ear?.cancel();
    if (_spoken) unawaited(const PhoneVoice().stop());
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

  /// Kept: a form left half way is filed as the page goes.
  String? _shopId;
  Ear? _ear;

  String _newKey() => switch (_kind) {
    ChatForm.repair => newRepairDraftKey(DateTime.now()),
    ChatForm.expense => draftKey('expense'),
    _ => newPurchaseDraftKey(DateTime.now()),
  };

  Map<String, Object?> _draftOf(FormTalk talk) => {
    ...talk.draft,
    if (_kind != ChatForm.expense) 'shopId': _shopId ?? '',
  };

  /// A form left half way stays, as the form's own do.
  Future<void> _keep() async {
    final talk = _talk;
    final drafts = _drafts;
    if (talk == null || drafts == null || talk.have.isEmpty) return;
    _talk = null;
    await drafts.write(_newKey(), _draftOf(talk));
    (_kind == ChatForm.repair ? repairDraftsTick : purchaseDraftsTick).value++;
  }

  // What was said ------------------------------------------------------------

  void _send([String? words, String? shown]) {
    final text = (words ?? _box.text).trim();
    if (text.isEmpty) return;
    if (words == null) {
      _box.clear();
      _spoken = false;
    }
    _say(shown ?? text, () => _hear(text));
  }

  /// The person's line at once, then the dots, then the answer (owner, 31
  /// Dec 2026: "Chat feels sudden").
  void _say(String mine, VoidCallback answer) {
    _finishThinking();
    setState(() {
      _lines.add(_Line.me(mine));
      _pending = answer;
    });
    _thinking = Timer(const Duration(milliseconds: 550), () {
      if (mounted) _finishThinking();
    });
    _down();
  }

  void _finishThinking() {
    _thinking?.cancel();
    final answer = _pending;
    if (answer == null) return;
    final from = _lines.length;
    setState(() {
      _pending = null;
      answer();
    });
    _aloud(_lines.skip(from));
    _down();
  }

  /// The last thing said to it was spoken, not typed.
  bool _spoken = false;

  /// The microphone: listens once, and what it heard is answered as if it
  /// were typed.
  ///
  /// [again]: opened by itself after a question said aloud. Quiet then only
  /// means nobody answered.
  Future<void> _listen({bool again = false}) async {
    final ear = _maybe<Ear>();
    final store = _maybe<ListenStore>();
    if (ear == null || store == null) return;
    final l = context.l10n;
    final app = Localizations.localeOf(context).languageCode;
    if (store.languageFor(app).isEmpty) {
      await showListenLanguages(context);
      return;
    }
    _finishThinking();
    _focus.unfocus();
    unawaited(_maybe<PhoneVoice>()?.stop());
    final (how, text) = await ear.listen(store.languageFor(app));
    if (!mounted) return;
    switch (how) {
      case Hearing.said:
        _spoken = true;
        _send(text);
        _spoken = true;
      case Hearing.stopped:
        _spoken = false;
      case Hearing.nothing when again:
        _spoken = false;
      case Hearing.nothing || Hearing.noMicrophone || Hearing.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              how == Hearing.nothing
                  ? l.earNothing
                  : how == Hearing.noMicrophone
                  ? l.earNoMic
                  : l.earFailed,
            ),
          ),
        );
    }
  }

  /// Said by the phone's own voice, to whoever spoke, when Settings has it
  /// on.
  void _aloud(Iterable<_Line> lines) {
    if (!_spoken || _maybe<ChatPrefs>()?.speak != true) return;
    final words = [
      for (final l in lines)
        if (!l.mine && l.text.isNotEmpty) l.text,
    ].join(' ');
    if (words.isEmpty) return;
    unawaited(_sayThenListen(words));
  }

  /// Says [words]; while a form is being filled the microphone then opens by
  /// itself for the answer, so the hands stay free.
  Future<void> _sayThenListen(String words) async {
    final voice = _maybe<PhoneVoice>();
    if (voice == null) return;
    final turn = _turn;
    final said = await voice.say(
      words,
      language: Localizations.localeOf(context).languageCode,
      rate: _maybe<VoicePrefs>()?.rate ?? 1,
      now: true,
      heard: true,
    );
    if (said != VoiceResult.ok) return;
    await voice.finished();
    if (!mounted ||
        !_spoken ||
        _ear?.state != EarState.idle ||
        _pending != null ||
        turn == null ||
        !identical(turn, _turn) ||
        turn.say == Say.ready ||
        _photo(turn) ||
        turn.field == kSignature ||
        _box.text.isNotEmpty ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    await _listen(again: true);
  }

  static final _native = RegExp('[\u0900-\u097F\u0B80-\u0BFF]');

  void _hear(String said) {
    final l = context.l10n;
    final talk = _talk;
    final asked = _turn?.field ?? '';
    // A name or an address stays as it was written.
    final own =
        talk != null &&
        const {
          'sellerName', 'customerName', 'sellerAddress', 'customerAddress', //
          'notes', 'note',
        }.contains(asked);
    final taught = withShortWords(said, _settings.chatWords);
    final text = !own && _native.hasMatch(taught) ? fromNative(taught) : taught;
    final order = readOrder(text);
    if (talk != null) {
      switch (order) {
        case ChatOrder.stop:
          final kept = talk.have.isNotEmpty;
          unawaited(_keep());
          _talk = _turn = null;
          _lines.add(
            _Line.it(kept ? l.chatStopped : l.chatHello, body: _canDo),
          );
          return;
        case ChatOrder.undo:
          return _show(talk.undo());
        case ChatOrder.details:
          _lines.add(_Line.it(l.chatSoFar, body: (_) => _soFar(talk)));
          return _askAgain();
        case _:
      }
      final question = readQuestion(text, strict: true);
      if (question != null) {
        _answer(question);
        return _askAgain();
      }
      final find = readSearch(text, strict: true);
      if (find != null && find.isNotEmpty) {
        _search(find);
        return _askAgain();
      }
      if (_phoneAsked && _byName(talk, text)) return;
      if (asked == 'sellerIdProof') {
        // "Aadhaar" alone: its form, for the number or a scan.
        final id = readIdProof(text);
        if (kIdTypes.contains(id)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_askId(id));
          });
          return _askAgain();
        }
      }
      final must = _turn?.canSkip == false && plainWords(text).contains('skip');
      return _show(talk.hear(own ? said : text), must: must);
    }
    if (_finding) {
      _finding = false;
      return _search(searchWords(text));
    }
    if (readTeaching(said) case (final short, final full)?) {
      return _learn(short, full);
    }
    switch (order) {
      case ChatOrder.thanks:
        _lines.add(_Line.it(l.chatThanks, body: _canDo));
        return;
      case ChatOrder.help || ChatOrder.stop:
        _lines.add(_Line.it(l.chatHello, body: _canDo));
        return;
      case _:
    }
    if (readForm(text) case final form?) return _start(form, text);
    if (readPage(text) case final page?) {
      final pages = pagesFor(context, page);
      if (pages.isNotEmpty) {
        final best =
            pages
                .where((p) => p.$1.toLowerCase() == page.toLowerCase())
                .firstOrNull ??
            pages.first;
        _lines.add(_Line.it(l.chatOpening(best.$1), body: _canDo));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) openPage(context, best.$3);
        });
        return;
      }
    }
    if (readQuestion(text) case final asked?) return _answer(asked);
    if (readSearch(text) case final find?) return _search(find);

    final money = ExpenseTalk(settings: _settings);
    final spent = money.read(text, const {});
    final reader = _buyForm();
    final facts = reader.read(text, const {});
    final phone = facts.any((h) => h.field == 'brand' || h.field == 'model');
    if (!phone &&
        readSpent(
          text,
          kind: spent.any((h) => h.field == 'kind'),
          amount: spent.any((h) => h.field == 'amount'),
        )) {
      return _start(ChatForm.expense, text);
    }
    const says = {'ram', 'rom', 'cameIn', 'purchasePrice', 'paidNow', 'imei'};
    final faults = _repairForm().issuesIn(plainWords(text)).isNotEmpty;
    switch (broughtFor(
      text,
      faults: faults,
      sizes: facts.any(
        (h) => const {'ram', 'rom', 'paidNow'}.contains(h.field),
      ),
    )) {
      case BroughtFor.buy:
        return _start(ChatForm.buy, text);
      case BroughtFor.repair:
        return _start(ChatForm.repair, text);
      case BroughtFor.askWhich:
        _lines.add(
          _Line.it(
            l.chatWhich,
            body: (_) => _Pills([
              (
                'as-buy',
                SolarIconsOutline.handMoney,
                l.chatBuy,
                () => _say(l.chatBuy, () => _start(ChatForm.buy, text)),
              ),
              (
                'as-repair',
                SolarIconsOutline.sledgehammer,
                l.chatRepair,
                () => _say(l.chatRepair, () => _start(ChatForm.repair, text)),
              ),
            ]),
          ),
        );
        return;
      case null:
    }
    if (facts.any((h) => says.contains(h.field))) {
      return _start(ChatForm.buy, text);
    }
    // Only a name: looked for, and offered to buy.
    final words = searchWords(text);
    if (words.isNotEmpty && (phone || _find(words).isNotEmpty)) {
      return _search(words, buy: phone ? text : '');
    }
    _lines.add(_Line.it(l.chatNotKnown, body: _canDo));
  }

  /// "Sam means Samsung", for the whole shop.
  void _learn(String short, String full) {
    final l = context.l10n;
    if (!canDo(context, Perm.settings, listen: false)) {
      _lines.add(_Line.it(l.chatRememberWord));
      return;
    }
    unawaited(_maybe<SettingsRepository>()?.setChatWord(short, full));
    _lines.add(_Line.it(l.chatLearned(short, full), body: _canDo));
  }

  /// The number is asked for: who it is can be said by name too.
  bool get _phoneAsked => const {
    'sellerPhone',
    'customerPhone',
  }.contains(_turn?.say == Say.sameCustomer ? '' : _turn?.field);

  KnownPerson _person(Customer c) => KnownPerson(
    id: c.id,
    name: c.name,
    phone: c.phone,
    address: c.address,
    idNumber: c.idNumber.isEmpty ? '' : joinIdProof(c.idType, c.idNumber),
    idPhotos: [
      for (final p in c.idPhotos)
        if (p.trim().isNotEmpty) p,
    ],
  );

  bool _byName(FormTalk talk, String text) {
    if (RegExp(r'\d').hasMatch(text) || text.trim().length < 2) return false;
    final found = _people(text);
    if (found.isEmpty) return false;
    if (found.length == 1) {
      _show(talk.propose(_person(found.single)));
    } else {
      _lines.add(
        _Line.it(context.l10n.chatWhichOne, body: (_) => _peopleRows(found)),
      );
    }
    return true;
  }

  /// The same people the form offers for these letters or figures.
  List<Customer> _people(String typed) => suggestCustomers(
    _maybe<CustomerRepository>()?.customers ?? const [],
    typed.trim(),
    limit: 3,
  );

  Widget _peopleRows(List<Customer> people) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final c in people)
        InkWell(
          key: Key('chat-person-${c.id}'),
          onTap: () => _pickPerson(c),
          child: DecoratedBox(
            decoration: kRowLine,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  const Icon(
                    SolarIconsOutline.user,
                    size: 20,
                    color: GreenWhite.greenInk,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c.name.isEmpty ? c.phone : c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kRowName,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(c.phone, style: kRowPrice),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  /// Somebody not in the book yet, as the customer box has it.
  Widget _newPersonRow() => InkWell(
    key: const Key('chat-person-new'),
    onTap: () => unawaited(_addPerson(_box.text.trim())),
    child: DecoratedBox(
      decoration: kRowLine,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            const Icon(
              SolarIconsOutline.userPlus,
              size: 20,
              color: GreenWhite.greenInk,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.addNewCustomer,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: kRowName,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// The shop's one form for a new customer, with its own rules; whoever it
  /// saves, or finds by the number, is picked.
  Future<void> _addPerson(String typed) async {
    final book = _maybe<CustomerRepository>();
    if (book == null) return;
    final number = !RegExp(r'[^\d\s+\-]').hasMatch(typed);
    final done = await showInputSheet<({Customer who, bool known})>(
      context: context,
      askBeforeClose: true,
      builder: (_) => NewCustomerForm(
        keyPrefix: 'chat',
        // A seller's name is a must, as on Buy phone.
        nameNeeded: _kind == ChatForm.buy,
        name: number ? '' : typed,
        phone: number ? typed : '',
        // Hidden customers too: the number is still theirs.
        known: () => book.withHidden,
        onSave: (c) => guardSave(context, () => book.save(c)),
      ),
    );
    if (done == null || !mounted) return;
    var who = done.who;
    if (who.hidden) {
      final back = await guardSave(
        context,
        () => book.save(who.copyWith(hidden: false)),
      );
      if (back == null || !mounted) return;
      who = back;
    }
    _pickPerson(who);
  }

  /// Tapped: it is them, nothing more to confirm.
  void _pickPerson(Customer c) {
    final talk = _talk;
    if (talk == null) return;
    _box.clear();
    _say(
      [c.name, c.phone].where((w) => w.isNotEmpty).join('\n'),
      () => _show(talk.put(talk.form.fromPerson(_person(c)))),
    );
  }

  void _askAgain() {
    final turn = _turn;
    if (turn == null) return;
    _lines.add(
      _Line.it(chatSays(context, turn, repair: _kind == ChatForm.repair)),
    );
  }

  // Buying a phone -------------------------------------------------------------

  BuyPhoneTalk _buyForm() => BuyPhoneTalk(
    settings: _settings,
    stock: _maybe<SecondHandRepository>()?.devices ?? const [],
    repairs: _maybe<ServiceRepository>()?.orders ?? const [],
    customers: _maybe<CustomerRepository>()?.customers ?? const [],
  );

  RepairTalk _repairForm() => RepairTalk(
    settings: _settings,
    stock: _maybe<SecondHandRepository>()?.devices ?? const [],
    repairs: _maybe<ServiceRepository>()?.orders ?? const [],
    customers: _maybe<CustomerRepository>()?.customers ?? const [],
  );

  /// Starts [form] with what [text] says of it. A form the chat cannot fill
  /// yet is opened, with the name and number put in.
  void _start(ChatForm form, String text) {
    final l = context.l10n;
    final perm = switch (form) {
      ChatForm.buy => Perm.phoneBuy,
      ChatForm.repair => Perm.repairTake,
      ChatForm.expense => Perm.expenseAdd,
      _ => null,
    };
    if (perm == null) {
      _lines.add(_Line.it(l.chatOpening(_formName(form)), body: _canDo));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openOther(form, whoIn(text)));
      });
      return;
    }
    if (!canDo(context, perm, listen: false)) {
      _lines.add(_Line.it(l.permNotForYou));
      return;
    }
    _kind = form;
    _agreed = _idSeen = false;
    _sign = null;
    final fill = switch (form) {
      ChatForm.repair => _repairForm(),
      ChatForm.expense => ExpenseTalk(settings: _settings),
      _ => _buyForm(),
    };
    final talk = _talk = FormTalk(fill);
    final first = talk.start();
    _show(fill.read(text, const {}).isEmpty ? first : talk.hear(text));
  }

  String _formName(ChatForm form) {
    final l = context.l10n;
    return switch (form) {
      ChatForm.bill => l.shortcutNewBill,
      ChatForm.enquiry => l.navNewEnquiry,
      ChatForm.customer => l.navNewCustomer,
      ChatForm.product => l.navNewProduct,
      ChatForm.task => l.taskNew,
      _ => l.supplier,
    };
  }

  Future<void> _openOther(
    ChatForm form,
    ({String name, String phone}) who,
  ) async {
    switch (form) {
      case ChatForm.bill:
        await openSaleSheet(
          context,
          initialName: who.name,
          initialPhone: who.phone,
        );
      case ChatForm.enquiry:
        await openEnquirySheet(
          context,
          initialName: who.name,
          initialPhone: who.phone,
        );
      case ChatForm.customer:
        await openCustomerSheet(context, phone: who.phone);
      case ChatForm.product:
        await openProductSheet(context);
      case ChatForm.task:
        await openTaskSheet(context);
      case _:
        openPage(context, '/suppliers');
    }
  }

  void _show(TalkTurn turn, {bool must = false}) {
    _turn = turn;
    final wanted = switch (turn.field) {
      _ when !_photo(turn) => 0,
      kPhonePhotos when _kind == ChatForm.repair => 4,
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
      _Line.it(
        chatSays(context, turn, repair: _kind == ChatForm.repair, must: must),
        took: took,
        changed: turn.changed,
      ),
    );
  }

  /// Whether this turn asks for photos.
  bool _photo(TalkTurn turn) =>
      (turn.say == Say.ask ||
          turn.say == Say.notClear ||
          turn.say == Say.problem) &&
      const {kPhonePhotos, kSellerPhoto, kIdPhotos}.contains(turn.field);

  void _photosDone() {
    final talk = _talk;
    final field = _turn?.field;
    if (talk == null || field == null) return;
    final shots = [..._shots];
    // "2 photos saved" would stand over the typing box.
    ScaffoldMessenger.of(context).clearSnackBars();
    _say(context.l10n.chatPhotosDone, () => _show(talk.photos(field, shots)));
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

  /// The seller's ID on the form's own small sheet: typed, or scanned.
  Future<void> _askId(String kind) async {
    final talk = _talk;
    final got = await askIdCard(context, keyPrefix: 'chat', proof: kind);
    if (got == null || got.proof.isEmpty || !mounted || talk != _talk) return;
    final card = got.card;
    final home = card == null
        ? ''
        : addressFromIdCard(card.address, pincode: card.pincode);
    _say(
      got.proof,
      () => _show(
        talk!.put({
          'sellerIdProof': got.proof,
          if (got.details.isNotEmpty) kIdText: got.details,
          // The card fills what is still empty, as in the form.
          if (card != null &&
              card.name.trim().isNotEmpty &&
              (talk.have['sellerName'] ?? '').isEmpty)
            'sellerName': card.name.trim(),
          if (card != null &&
              home.isNotEmpty &&
              (talk.have['sellerAddress'] ?? '').isEmpty)
            'sellerAddress': home,
        }),
      ),
    );
  }

  /// Saves here, through the form itself, unseen. What it will not take is
  /// asked for again.
  Future<void> _save() async {
    final talk = _talk;
    final drafts = _drafts;
    if (talk == null || drafts == null) return;
    final l = context.l10n;
    final key = _newKey();
    await drafts.write(key, _draftOf(talk));
    if (!mounted) return;
    Map<String, String>? needs;
    void hear(Map<String, String> errors) => needs = errors;
    String? saved;
    switch (_kind) {
      case ChatForm.repair:
        saved = (await openServiceSheet(
          context,
          draft: key,
          saveUnseen: hear,
        ))?.orderNumber;
      case ChatForm.expense:
        await openExpenseSheet(context, saveUnseen: hear);
        if (needs == null) saved = '';
      case _:
        saved = (await openPurchaseSheet(
          context,
          draft: key,
          saveUnseen: hear,
        ))?.title;
    }
    if (saved == null) await drafts.clear(key);
    if (!mounted) return;
    final missing = needs;
    if (saved == null && (missing == null || missing.isEmpty)) return;
    setState(() {
      if (saved != null) {
        _talk = _turn = null;
        _lines.add(
          _Line.it(
            saved.isEmpty ? l.chatSpentSaved : l.chatSaved(saved),
            body: _canDo,
          ),
        );
        return;
      }
      const chatNames = {
        'customer': 'customerPhone',
        'expectedCompletionAt': kReadyBy,
        'sellerIdVerified': kIdPhotos,
      };
      final wants = {
        for (final e in missing!.entries) chatNames[e.key] ?? e.key: e.value,
      };
      final fields = [
        for (final f in talk.form.fields(talk.have))
          if (wants.containsKey(f.key)) f.key,
      ];
      final why = wants[fields.firstOrNull ?? wants.keys.first] ?? '';
      if (why.isNotEmpty) _lines.add(_Line.it(ruleText(context, why)));
      if (fields.isNotEmpty) _show(talk.askFor(fields.first));
    });
    _aloud(_lines.skip(_lines.length - 1));
    _down();
  }

  /// Opens the form, filled in, for whatever the chat does not ask.
  Future<void> _openForm() async {
    final talk = _talk;
    final drafts = _drafts;
    if (talk == null || drafts == null) return;
    final key = _newKey();
    // From here the form keeps it: closed half way it is a draft.
    _talk = null;
    await drafts.write(key, _draftOf(talk));
    if (!mounted) return;
    final l = context.l10n;
    var kept = l.buyDraftKept;
    String? saved;
    switch (_kind) {
      case ChatForm.repair:
        kept = l.repDraftKept;
        saved = (await openServiceSheet(context, draft: key))?.orderNumber;
      case ChatForm.expense:
        await openExpenseSheet(context);
        kept = l.chatThanks;
      case _:
        saved = (await openPurchaseSheet(context, draft: key))?.title;
    }
    if (!mounted) return;
    setState(() {
      _turn = null;
      _lines.add(
        _Line.it(saved == null ? kept : l.chatSaved(saved), body: _canDo),
      );
    });
    _down();
  }

  // Questions about the shop -------------------------------------------------

  void _answer(ShopQuestion asked) {
    final l = context.l10n;
    final now = DateTime.now();
    final range = asked.range(now);
    final when = switch (asked.days) {
      AskDays.today => l.chatWhenToday,
      AskDays.yesterday => l.chatWhenYesterday,
      AskDays.week => l.chatWhenWeek,
      AskDays.month => l.chatWhenMonth,
    };
    final today = asked.days == AskDays.today;
    final orders =
        _maybe<ServiceRepository>()?.orders ?? const <ServiceOrder>[];
    final stock =
        _maybe<SecondHandRepository>()?.devices ?? const <SecondHandDevice>[];
    final sales = _maybe<SalesRepository>()?.sales ?? const <Sale>[];
    bool may(Perm p) => canDo(context, p, listen: false);
    void refuse() => _lines.add(_Line.it(l.permNotForYou));

    switch (asked.about) {
      case AskAbout.repairs:
        final d = RepairDay(orders, range);
        _lines.add(
          _Line.it(switch (asked.days) {
            AskDays.today => l.chatRepairsToday,
            AskDays.yesterday => l.chatRepairsY,
            _ => l.chatRepairsR(when),
          }, body: (_) => _RepairsAnswer(d, today: today)),
        );
      case AskAbout.readyRepairs || AskAbout.openRepairs:
        final ready = asked.about == AskAbout.readyRepairs;
        final rows = [
          for (final o in orders)
            if (ready
                ? isReady(o.status)
                : !isClosed(o.status) && !isReady(o.status))
              o,
        ];
        _lines.add(
          _Line.it(
            ready
                ? l.chatReadyN('${rows.length}')
                : l.chatWorkN('${rows.length}'),
            body: (_) => _RepairRows(rows),
          ),
        );
      case AskAbout.owing:
        if (!may(Perm.homeMoney) && !may(Perm.collectDue)) return refuse();
        final people = [
          for (final p in peopleOwing(sales, orders))
            if (asked.who.isEmpty || sameName(asked.who, p.name)) p,
        ];
        final sum = people.fold<num>(0, (t, p) => t + p.outstanding);
        _lines.add(
          _Line.it(
            people.isEmpty
                ? asked.who.isEmpty
                      ? l.chatOwesNone
                      : l.chatOwesNot(asked.who)
                : people.length == 1
                ? l.chatOwesThey(
                    people.single.name.isEmpty
                        ? people.single.phone
                        : people.single.name,
                    rupees(sum),
                  )
                : l.chatOwing('${people.length}', rupees(sum)),
            body: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in people.take(_kAnswerRows))
                  _AnswerRow(
                    icon: SolarIconsOutline.user,
                    title: p.name.isEmpty ? p.phone : p.name,
                    line: p.name.isEmpty ? '' : p.phone,
                    end: rupees(p.outstanding),
                    route: '/due-payments',
                  ),
                const SizedBox(height: 10),
                WideButton(
                  key: const Key('chat-open-dues'),
                  icon: SolarIconsOutline.walletMoney,
                  label: l.chatOpenDues,
                  onPressed: () => openPage(context, '/due-payments'),
                ),
              ],
            ),
          ),
        );
      case AskAbout.money || AskAbout.profit:
        final profit = asked.about == AskAbout.profit;
        if (!may(Perm.reports) ||
            profit && !canSeeMargins(context, listen: false)) {
          return refuse();
        }
        final expenses =
            _maybe<ExpenseRepository>()?.expenses ?? const <Expense>[];
        // The Reports page's own reckoning, never a second one.
        final book = buildCashBook(
          range: range,
          sales: sales,
          orders: orders,
          stock: stock,
          expenses: expenses,
          suppliers: _maybe<SupplierRepository>()?.purchases ?? const [],
          customers: _maybe<CustomerRepository>()?.withHidden ?? const [],
        );
        final num sum;
        if (profit) {
          final costs = {
            for (final p in _maybe<ProductRepository>()?.products ?? const [])
              p.id: p.costPrice,
          };
          sum = buildProfit(
            range: range,
            sales: sales,
            orders: orders,
            stock: stock,
            expenses: expenses,
            fallbackCost: (line) => costs[line.recordId] ?? 0,
          ).total;
        } else {
          sum = buildReport(
            range: range,
            sales: sales,
            orders: orders,
            stock: stock,
            customers: const [],
          ).takings;
        }
        _lines.add(
          _Line.it(
            profit
                ? l.chatProfitR(when, rupees(sum))
                : l.chatSalesR(when, rupees(sum)),
            body: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChatFigures([
                  (
                    SolarIconsOutline.walletMoney,
                    l.chatMoneyCame,
                    rupees(book.moneyIn),
                  ),
                  for (final m in book.byMethod)
                    if (m.moneyIn > 0)
                      (
                        kPayIcons[m.method] ?? SolarIconsOutline.walletMoney,
                        shopValue(context, m.method),
                        rupees(m.moneyIn),
                      ),
                  (
                    SolarIconsOutline.handMoney,
                    l.chatMoneyWent,
                    rupees(book.moneyOut),
                  ),
                ]),
                const SizedBox(height: 10),
                WideButton(
                  key: const Key('chat-open-reports'),
                  icon: SolarIconsOutline.chartSquare,
                  label: l.chatOpenReports,
                  onPressed: () => openPage(
                    context,
                    today ? '/reports?period=today' : '/reports',
                  ),
                ),
              ],
            ),
          ),
        );
      case AskAbout.stock:
        final rows = phonesInOn([
          for (final d in stock)
            if (!d.isSold) d,
        ], DateRange(DateTime(2000), now));
        _lines.add(
          _Line.it(
            l.chatStockN('${rows.length}'),
            body: (_) => _PhonesAnswer(rows, sold: false, costs: false),
          ),
        );
      case AskAbout.phonesIn || AskAbout.phonesSold:
        final sold = asked.about == AskAbout.phonesSold;
        final rows = sold
            ? phonesSoldOn(stock, range)
            : phonesInOn(stock, range);
        final n = '${rows.length}';
        // What was paid is for those who may see it.
        final costs = !sold && may(Perm.seeCosts);
        final sum = rows.fold<num>(0, (t, d) => t + d.purchasePrice);
        _lines.add(
          _Line.it(
            [
              switch ((sold, asked.days)) {
                (false, AskDays.today) => l.chatPhonesIn(n),
                (false, AskDays.yesterday) => l.chatPhonesInY(n),
                (false, _) => l.chatPhonesInR(when, n),
                (true, AskDays.today) => l.chatPhonesSold(n),
                (true, AskDays.yesterday) => l.chatPhonesSoldY(n),
                (true, _) => l.chatPhonesSoldR(when, n),
              },
              if (costs && rows.isNotEmpty) l.chatPaidSum(rupees(sum)),
            ].join(' '),
            body: (_) => _PhonesAnswer(rows, sold: sold, costs: costs),
          ),
        );
    }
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

  /// What it can do, each a button: the ones this phone picked in Settings.
  Widget _canDo(BuildContext context) {
    final l = context.l10n;
    final prefs = _maybe<ChatPrefs>();
    return _Pills([
      for (final b in prefs?.buttons ?? kChatButtonsFirst)
        if (chatButtonFor(context, b) case final look?)
          (
            b,
            look.icon,
            look.label,
            () => switch (b) {
              'buy' => _say(l.chatBuy, () => _start(ChatForm.buy, '')),
              'repair' => _say(l.chatRepair, () => _start(ChatForm.repair, '')),
              'expense' => _say(
                l.chatExpense,
                () => _start(ChatForm.expense, ''),
              ),
              'find' => _send('find', look.label),
              _ => _say(look.label, () {
                _answer(
                  ShopQuestion(switch (b) {
                    'money' => AskAbout.money,
                    'owes' => AskAbout.owing,
                    'phones' => AskAbout.phonesIn,
                    'repairs' => AskAbout.repairs,
                    'ready' => AskAbout.readyRepairs,
                    'left' => AskAbout.openRepairs,
                    _ => AskAbout.stock,
                  }),
                );
              }),
            },
          ),
    ]);
  }

  /// The typing row, or how it is listening.
  Widget _withEar(Widget typing) {
    final ear = _maybe<Ear>();
    if (ear == null) return typing;
    return ListenableBuilder(
      listenable: ear,
      builder: (context, _) =>
          ear.state == EarState.idle ? typing : ListeningRow(ear),
    );
  }

  /// Which form is being filled, and the way out of it (owner, 31 Dec
  /// 2026: "Once the form start I can't cancel").
  Widget _formBar(BuildContext context) {
    final l = context.l10n;
    final look = chatButtonFor(context, _kind.name);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: kRowLine,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              if (look != null) ...[
                Icon(look.icon, size: 20, color: GreenWhite.greenInk),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  look?.label ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kRowName,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const Key('chat-cancel'),
                onPressed: () => _send('cancel', l.cancel),
                icon: const Icon(SolarIconsOutline.closeCircle, size: 18),
                label: Text(l.cancel, maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Everything put in so far.
  Widget _soFar(FormTalk talk) => _Facts([
    for (final f in talk.form.fields(talk.have))
      if (talk.have[f.key] case final v? when v.isNotEmpty) Heard(f.key, v),
    for (final e in talk.have.entries)
      if (e.key.startsWith(kCheckField) || e.key.startsWith(kCostField))
        Heard(e.key, e.value),
  ], onChange: _change);

  /// The seller's word, as the form's last step has it.
  List<Widget> _signButtons(BuildContext context) {
    final l = context.l10n;
    final cards = splitPhotos(_talk?.have[kIdPhotos])
        .where((p) => p.isNotEmpty)
        .length;
    return [
      PurchaseDeclaration(
        terms: purchaseTermsOf(context),
        agreed: _agreed,
        idVerified: _idSeen,
        signature: _sign,
        signatureError: null,
        onAgreed: (v) => setState(() => _agreed = v),
        onIdVerified: (v) {
          // No tick for an ID nobody can show: its photos first.
          if (v && cards < 2) {
            final talk = _talk;
            if (talk == null) return;
            return _say(l.idCheckedTitle, () => _show(talk.askFor(kIdPhotos)));
          }
          setState(() => _idSeen = v);
        },
        onSigned: (s) => setState(() => _sign = s),
      ),
      if ((_sign ?? '').isNotEmpty) ...[
        const SizedBox(height: 10),
        WideButton(
          key: const Key('chat-signed'),
          filled: true,
          icon: SolarIconsOutline.checkCircle,
          label: l.chatPhotosDone,
          onPressed: () {
            final talk = _talk;
            final sign = _sign;
            if (talk == null || sign == null) return;
            _say(
              l.signed,
              () => _show(
                talk.put({
                  if (_agreed) kAgreed: 'yes',
                  if (_idSeen) kIdSeen: 'yes',
                  kSignature: sign,
                }),
              ),
            );
          },
        ),
      ],
    ];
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
              _say(l.chatBuyThis(phone), () => _start(ChatForm.buy, phone));
            },
          ),
      ];
    }
    final skip = (
      'skip',
      SolarIconsOutline.altArrowRight,
      _skipWord(l, turn.field),
      () => _send('skip', _skipWord(l, turn.field)),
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
          _soFar(_talk!),
          const SizedBox(height: 10),
          WideButton(
            key: const Key('chat-save'),
            filled: true,
            icon: SolarIconsOutline.checkCircle,
            label: l.chatSaveNow,
            onPressed: _save,
          ),
          const SizedBox(height: 8),
          WideButton(
            key: const Key('chat-open-form'),
            icon: SolarIconsOutline.documentText,
            label: l.chatSeeForm,
            onPressed: _openForm,
          ),
        ];
      case Say.ask || Say.notClear || Say.problem:
        break;
    }
    if (_photo(turn)) return _photoButtons(context, turn);
    final field = turn.field;
    if (field == kSignature) return _signButtons(context);
    if (_phoneAsked && _box.text.trim().isNotEmpty) {
      // Who is being typed: found over the box.
      return const [];
    }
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
        // Which card it is: each opens its number box and scanner.
        if (field == 'sellerIdProof')
          for (final kind in kIdTypes)
            (
              'id-$kind',
              SolarIconsOutline.userId,
              shopValue(context, kind),
              () => _askId(kind),
            ),
        for (final c in turn.choices.take(field == kIssues ? 10 : 6))
          (
            'pick-$c',
            kPayIcons[c] ??
                switch (c) {
                  kIntakeWorks || kFull => SolarIconsOutline.checkCircle,
                  kIntakeDead ||
                  kNoId ||
                  kUnread => SolarIconsOutline.closeCircle,
                  kIdByPhoto => SolarIconsOutline.camera,
                  _ => chatIcon(field),
                },
            chatValue(context, field, c),
            () => _send(
              // As a person says it: "noDisplay" is only the saved word.
              c == kIntakeNoDisplay ? 'no display' : c,
              chatValue(context, field, c),
            ),
          ),
        if (field == 'paidNow')
          (
            'pick-0',
            SolarIconsOutline.clockCircle,
            l.chatPaidNone,
            () => _send('0', l.chatPaidNone),
          ),
        if (field == kReadyBy)
          for (final (i, day) in const [
            'today',
            'tomorrow',
            'in 2 days',
          ].indexed)
            (
              'day-$i',
              SolarIconsOutline.calendar,
              chatValue(
                context,
                field,
                '${DateTime.now().add(Duration(days: i))}',
              ),
              () => _send(
                day,
                chatValue(
                  context,
                  field,
                  '${DateTime.now().add(Duration(days: i))}',
                ),
              ),
            ),
        if (turn.canSkip) skip,
      ]),
    ];
  }

  static String _skipWord(AppLocalizations l, String field) => switch (field) {
    'lockValue' => l.chatNoLock,
    'advancePaid' => l.chatNoAdvance,
    _ => l.tourSkip,
  };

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
    // As many as the form will not do without.
    final enough = card
        ? turn.canSkip || _shots.every((s) => s.isNotEmpty)
        : _kind == ChatForm.repair
        ? _shots.any((s) => s.isNotEmpty)
        : _shots.first.isNotEmpty;
    final names = card
        ? [('front', l.photoIdFront), ('back', l.photoIdBack)]
        : [
            ('front', l.photoSlotFront),
            ('back', l.photoSlotBack),
            if (_kind == ChatForm.repair) ...[
              ('extra', l.photoSlotExtra),
              ('more', l.photoNumbered('4')),
            ] else ...[
              ('left', l.photoSlotLeft),
              ('right', l.photoSlotRight),
              ('topBottom', l.photoSlotTopBottom),
              ('extra', l.photoSlotExtra),
            ],
          ];
    Future<void> put(int i, String url) async {
      if (mounted) setState(() => _shots[i] = url);
    }

    return [
      PhotoStrip(
        keyPrefix: card ? 'chat-id' : 'chat-photo',
        title: chatLabel(context, turn.field),
        slots: _shots.length,
        required: !turn.canSkip,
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
      if (enough && _shots.any((s) => s.isNotEmpty))
        WideButton(
          key: const Key('chat-photos-done'),
          filled: true,
          icon: SolarIconsOutline.checkCircle,
          label: l.chatPhotosDone,
          onPressed: _photosDone,
        )
      else if (turn.canSkip)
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
    final thinking = _pending != null;
    Widget arrive(_Line line, Widget child) => _arrived[line] ?? false
        ? child
        : ChatArrive(
            key: ObjectKey(line),
            onArrived: () => _arrived[line] = true,
            child: child,
          );
    final speaks = _box.text.trim().isEmpty && _maybe<Ear>() != null;
    final talk = _talk;
    final asking = talk == null ? '' : _turn?.field ?? '';
    final people =
        _phoneAsked && talk != null && _box.text.trim().isNotEmpty && !thinking
        ? _people(_box.text)
        : const <Customer>[];
    final rows = <Widget>[
      if (_lines.isEmpty)
        _Bubble(child: _Said(l.chatHello, under: [_canDo(context)])),
      for (final (i, line) in _lines.indexed)
        if (line.mine)
          arrive(line, _Mine(line.text))
        else
          arrive(
            line,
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
                  if (i == last && !thinking) ..._buttons(context),
                ],
              ),
            ),
          ),
      if (thinking) const _Bubble(child: ChatTyping()),
    ];
    return Column(
      children: [
        if (talk != null) _formBar(context),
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
        if (_phoneAsked &&
            talk != null &&
            _box.text.trim().isNotEmpty &&
            !thinking)
          Padding(
            key: const Key('chat-people'),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_peopleRows(people), _newPersonRow()],
            ),
          ),
        _Offers(
          (_help ??= WordHelp(
            _buyForm().memory.lists,
            phones: [
              for (final p in _maybe<ProductRepository>()?.products ?? const [])
                ...phonesIn(p.compatibleModels),
            ],
          )).offers(
            _box.text,
            asking: asking,
            brand: talk?.have['brand'] ?? '',
            model: talk?.have['model'] ?? '',
          ),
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
            child: _withEar(
              Row(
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
                      key: Key(speaks ? 'chat-mic' : 'chat-send'),
                      tooltip: speaks ? l.earSpeak : l.send,
                      style: IconButton.styleFrom(
                        backgroundColor: GreenWhite.green,
                        foregroundColor: GreenWhite.onGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      // Nothing typed: the microphone stands here.
                      onPressed: speaks ? () => unawaited(_listen()) : _send,
                      icon: Icon(
                        speaks
                            ? SolarIconsOutline.microphone
                            : SolarIconsOutline.plain,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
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

/// Repairs, a line each, and the way to all of them.
class _RepairRows extends StatelessWidget {
  const _RepairRows(this.rows);

  final List<ServiceOrder> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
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
        label: context.l10n.chatOpenRepairs,
        onPressed: () => openPage(context, '/service'),
      ),
    ],
  );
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
        _RepairRows(rows),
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
