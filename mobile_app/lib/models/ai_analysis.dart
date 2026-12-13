/// Status layanan Analisis AI dari `GET /api/ai-analysis`.
class AiAnalysis {
  const AiAnalysis({
    required this.available,
    required this.reason,
    this.provider,
  });

  final bool available;
  final String reason;
  final String? provider;

  factory AiAnalysis.fromJson(Map<String, dynamic> json) => AiAnalysis(
        available: json['available'] == true,
        reason: json['reason']?.toString() ??
            'Layanan analisis AI belum dikonfigurasi di server.',
        provider: json['provider']?.toString(),
      );
}
