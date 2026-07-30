class Job {
  Job({
    required this.id,
    required this.logoText,
    required this.role,
    required this.company,
    required this.salary,
    required this.location,
    required this.tags,
    this.applied = false,
  });

  final int id;
  final String logoText;
  final String role;
  final String company;
  final String salary;
  final String location;
  final List<String> tags;
  bool applied;
}

class WorkHistory {
  const WorkHistory({
    required this.logoText,
    required this.role,
    required this.company,
    required this.rating,
    required this.dates,
    required this.review,
  });

  final String logoText;
  final String role;
  final String company;
  final double rating;
  final String dates;
  final String review;
}

class SavedCv {
  const SavedCv({
    required this.id,
    required this.name,
    required this.text,
    required this.review,
    required this.skills,
    required this.createdAt,
    this.aiAnalysis,
  });

  final int id;
  final String name;
  final String text;
  final String review;
  final List<String> skills;
  final DateTime createdAt;
  final AiJobAnalysis? aiAnalysis;
}

class AiJobAnalysis {
  const AiJobAnalysis({
    required this.summary,
    required this.detectedSkills,
    required this.matches,
    required this.sessionId,
  });

  final String summary;
  final List<String> detectedSkills;
  final Map<int, AiJobMatch> matches;
  final String sessionId;
}

class AiJobMatch {
  const AiJobMatch({
    required this.jobId,
    required this.score,
    required this.reasons,
  });

  final int jobId;
  final int score;
  final List<String> reasons;
}

class AiContractAnalysis {
  const AiContractAnalysis({
    required this.summary,
    required this.clauses,
    required this.sessionId,
  });

  final String summary;
  final List<AiContractClause> clauses;
  final String sessionId;
}

class AiContractClause {
  const AiContractClause({
    required this.severity,
    required this.text,
    required this.note,
  });

  final String severity;
  final String text;
  final String note;

  bool get needsAttention => severity.toLowerCase() == 'high';
}

enum BarangayCertificateStatus { notRequested, processing, released }

enum EducationLevel { college, highSchool }

enum ContractView { employer, employee }
