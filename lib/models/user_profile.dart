class UserProfile {
  final int? id;
  final String name;
  final String studentId;
  final String course;
  final String school;
  final String company;
  final String supervisor;
  final String contact;
  final double requiredHours;
  final String username;

  const UserProfile({
    this.id,
    this.name = 'OJT Student',
    this.studentId = 'N/A',
    this.course = 'Not set',
    this.school = 'Not set',
    this.company = 'Not set',
    this.supervisor = 'Not set',
    this.contact = 'Not set',
    this.requiredHours = 486,
    this.username = '',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'studentId': studentId,
        'course': course,
        'school': school,
        'company': company,
        'supervisor': supervisor,
        'contact': contact,
        'requiredHours': requiredHours,
        'username': username,
      };

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
        id: m['id'] as int?,
        name: (m['name'] as String?)?.isNotEmpty == true
            ? m['name']
            : 'OJT Student',
        studentId: (m['studentId'] as String?)?.isNotEmpty == true
            ? m['studentId']
            : 'N/A',
        course: (m['course'] as String?)?.isNotEmpty == true
            ? m['course']
            : 'Not set',
        school: (m['school'] as String?)?.isNotEmpty == true
            ? m['school']
            : 'Not set',
        company: (m['company'] as String?)?.isNotEmpty == true
            ? m['company']
            : 'Not set',
        supervisor: (m['supervisor'] as String?)?.isNotEmpty == true
            ? m['supervisor']
            : 'Not set',
        contact: (m['contact'] as String?)?.isNotEmpty == true
            ? m['contact']
            : 'Not set',
        requiredHours:
            (m['requiredHours'] as num?)?.toDouble() ?? 486,
        username: m['username'] ?? '',
      );

  UserProfile copyWith({
    int? id,
    String? name,
    String? studentId,
    String? course,
    String? school,
    String? company,
    String? supervisor,
    String? contact,
    double? requiredHours,
    String? username,
  }) =>
      UserProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        studentId: studentId ?? this.studentId,
        course: course ?? this.course,
        school: school ?? this.school,
        company: company ?? this.company,
        supervisor: supervisor ?? this.supervisor,
        contact: contact ?? this.contact,
        requiredHours: requiredHours ?? this.requiredHours,
        username: username ?? this.username,
      );
}
