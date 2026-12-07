import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';

class FaqEntry {
  final int id;
  final int? trekId;
  final String question;
  final String answer;

  const FaqEntry({
    required this.id,
    required this.trekId,
    required this.question,
    required this.answer,
  });

  factory FaqEntry.fromJson(Map<String, dynamic> json) {
    return FaqEntry(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      trekId: int.tryParse(json['trek_id']?.toString() ?? ''),
      question: AgencyInfo._stripHtml(json['question']?.toString() ?? ''),
      answer: AgencyInfo._stripHtml(json['answer']?.toString() ?? ''),
    );
  }
}

class TeamMemberInfo {
  final String name;
  final String role;
  final String languages;
  final String phone;
  final String email;

  const TeamMemberInfo({
    required this.name,
    required this.role,
    required this.languages,
    required this.phone,
    required this.email,
  });

  factory TeamMemberInfo.fromJson(Map<String, dynamic> json) {
    return TeamMemberInfo(
      name: json['name']?.toString().trim() ?? '',
      role: json['role']?.toString().trim() ?? '',
      languages: json['languages']?.toString().trim() ?? '',
      phone: json['phone']?.toString().trim() ?? '',
      email: json['email']?.toString().trim() ?? '',
    );
  }
}

class AgencyInfo {
  final String title;
  final String introContent;
  final String ethicsContent;
  final String pullQuote;
  final List<TeamMemberInfo> teamMembers;

  const AgencyInfo({
    required this.title,
    required this.introContent,
    required this.ethicsContent,
    required this.pullQuote,
    required this.teamMembers,
  });

  factory AgencyInfo.fromJson(Map<String, dynamic> json) {
    final rawTeam = json['team_members'];
    final team = rawTeam is List
        ? rawTeam
            .whereType<Map<String, dynamic>>()
            .map(TeamMemberInfo.fromJson)
            .toList()
        : <TeamMemberInfo>[];

    return AgencyInfo(
      title: json['title']?.toString().trim() ?? 'Celtic Trekking',
      introContent: _stripHtml(json['intro_content']?.toString() ?? ''),
      ethicsContent: _stripHtml(json['ethics_content']?.toString() ?? ''),
      pullQuote: json['pull_quote']?.toString().trim() ?? '',
      teamMembers: team,
    );
  }

  static String _stripHtml(String html) => html
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&mdash;', '—')
      .replaceAll('&ndash;', '–')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

class LegalBlock {
  final String title;
  final List<String> paragraphs;

  const LegalBlock({
    required this.title,
    required this.paragraphs,
  });

  factory LegalBlock.fromJson(Map<String, dynamic> json) {
    final rawParas = json['paragraphs'];
    final paras = rawParas is List
        ? rawParas
            .map((e) => AgencyInfo._stripHtml(e?.toString() ?? ''))
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];
    return LegalBlock(
      title: AgencyInfo._stripHtml(json['title']?.toString() ?? ''),
      paragraphs: paras,
    );
  }
}

class LegalInfo {
  final Map<String, String> terms;
  final List<LegalBlock> blocks;

  const LegalInfo({
    required this.terms,
    required this.blocks,
  });

  factory LegalInfo.fromJson(Map<String, dynamic> json) {
    final rawTerms = json['terms'] as Map<String, dynamic>? ?? const {};
    final termsMap = <String, String>{};
    rawTerms.forEach((k, v) {
      final clean = AgencyInfo._stripHtml(v?.toString() ?? '');
      if (clean.isNotEmpty) termsMap[k] = clean;
    });

    final legalNotice = json['legal_notice'] as Map<String, dynamic>? ?? const {};
    final rawBlocks = legalNotice['blocks'];
    final blocksList = rawBlocks is List
        ? rawBlocks
            .whereType<Map<String, dynamic>>()
            .map(LegalBlock.fromJson)
            .toList()
        : <LegalBlock>[];

    return LegalInfo(terms: termsMap, blocks: blocksList);
  }
}

/// Repository fetching FAQs, Agency story/team, and Legal terms.
class InfoRepository {
  final ApiClient _client;

  InfoRepository({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<FaqEntry>> fetchFaqs({int? trekId}) async {
    final params = <String, String>{
      'locale': AppSession().locale,
      if (trekId != null) 'trek_id': '$trekId' else 'general_only': '1',
    };
    final decoded = await _client.getJson(ApiConstants.faqs, queryParams: params);
    if (decoded == null || decoded['data'] is! List) {
      throw Exception('Failed to load FAQs.');
    }
    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(FaqEntry.fromJson)
        .toList();
  }

  Future<AgencyInfo> fetchAgency() async {
    final decoded = await _client.getJson(
      ApiConstants.agency,
      queryParams: {'locale': AppSession().locale},
    );
    if (decoded == null || decoded['data'] is! Map<String, dynamic>) {
      throw Exception('Failed to load agency info.');
    }
    return AgencyInfo.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<LegalInfo> fetchLegal() async {
    final decoded = await _client.getJson(
      ApiConstants.legal,
      queryParams: {'locale': AppSession().locale},
    );
    if (decoded == null || decoded['data'] is! Map<String, dynamic>) {
      throw Exception('Failed to load legal info.');
    }
    return LegalInfo.fromJson(decoded['data'] as Map<String, dynamic>);
  }
}
