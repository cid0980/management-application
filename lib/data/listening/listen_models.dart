/// THE LANGUAGES THE ASSISTANT CAN LISTEN IN (owner, 30-31 December 2026)
///
/// Each is a file downloaded once and used on the phone: nothing said ever
/// leaves it. Each address names one fixed version, and what arrives is
/// checked against its sha256 before it is used.
library;

/// One file of a language.
typedef ListenFile = ({String name, int bytes, String sha256});

class ListenLanguage {
  const ListenLanguage({
    required this.code,
    required this.name,
    required this.source,
    required this.files,
  });

  /// 'en', 'ta' or 'hi', as the app's own languages.
  final String code;

  /// In its own script, as a language is always listed.
  final String name;
  final String source;
  final List<ListenFile> files;

  int get bytes => files.fold(0, (t, f) => t + f.bytes);
  Uri address(ListenFile f) => Uri.parse('$source/${f.name}');
}

const String kListenModel = 'model.int8.onnx';
const String kListenTokens = 'tokens.txt';

const List<ListenLanguage> kListenLanguages = [
  // CC-BY-4.0 (NVIDIA Parakeet).
  ListenLanguage(
    code: 'en',
    name: 'English',
    source: 'https://huggingface.co/VocaHQ/sherpa-onnx-nemo-parakeet-tdt-ctc-110m-en-int8/resolve/43869f73831659dd8b0ccee617ee42474b7aa974',
    files: [
      (
        name: kListenTokens,
        bytes: 9953,
        sha256:
            '450e56bd2f036fe5b6aa821865838cc5aa9d8b0106134ce9a9ba0664abe6cd10',
      ),
      (
        name: kListenModel,
        bytes: 131652171,
        sha256:
            '9177a9146cf32ee0cc8152276ef95116f312018d316be37ccf57f7efea81fc1a',
      ),
    ],
  ),
  // MIT (AI4Bharat IndicConformer).
  ListenLanguage(
    code: 'ta',
    name: 'தமிழ்',
    source: 'https://huggingface.co/csndhanasekar/sherpa-onnx-indicconformer-ta-int8/resolve/a41ba03ed8e489eda5e108cb49099b7c9cf83e8b',
    files: [
      (
        name: kListenTokens,
        bytes: 3299,
        sha256:
            '61c6ad5e1d4b28ebbd38853209cf169bdc4dcd62cc32d9ec5185f3530371636d',
      ),
      (
        name: kListenModel,
        bytes: 137563718,
        sha256:
            'dfedd42ca1a143fa0f08808b6b5d8f03d1a86e904d68375b335e39417128c0de',
      ),
    ],
  ),
  // MIT (AI4Bharat IndicConformer).
  ListenLanguage(
    code: 'hi',
    name: 'हिन्दी',
    source: 'https://huggingface.co/meetsync/indic-conformer-onnx-sherpa/resolve/e19ba0d2f49c243fe4ce79ae3334526a03e753ae',
    files: [
      (
        name: kListenTokens,
        bytes: 73238,
        sha256:
            '743aeb755c4489bc734a6705578552b072ffb45055aeeb5db19ae7761a424882',
      ),
      (
        name: kListenModel,
        bytes: 196977855,
        sha256:
            'b99a01834cd1a72cd9be682a0b9543df6b152ef7dfceba88d3dbf59fbb77075d',
      ),
    ],
  ),
];

ListenLanguage? listenLanguage(String code) =>
    kListenLanguages.where((l) => l.code == code).firstOrNull;
