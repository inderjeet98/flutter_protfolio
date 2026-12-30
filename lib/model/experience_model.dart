class Experience {
  final String title;
  final String organization;
  final String location;
  final String period;
  final String description;

  const Experience({
    required this.title,
    required this.organization,
    required this.location,
    required this.period,
    required this.description,
  });
}

// Most recent first.
const List<Experience> experienceList = [
  Experience(
    title: 'Flutter Developer',
    organization: 'Kendriya Vidyalaya Sangathan (HQ)',
    location: 'New Delhi',
    period: 'Jan 2026 – Present',
    description: "Builds KVS's mobile apps end to end: the Flutter apps for Android, iOS and web, their Node.js back ends, and parts of the PHP portal.",
  ),
  Experience(
    title: 'Flutter Developer',
    organization: 'Digixito Media Pvt. Ltd.',
    location: 'New Delhi',
    period: 'Feb 2025 – Jan 2026',
    description: 'Led Flutter development of an auction marketplace app and an AI learning app.',
  ),
  Experience(
    title: 'Flutter Developer',
    organization: 'Erekrut HR Automation Solution Pvt. Ltd.',
    location: 'New Delhi',
    period: 'Aug 2023 – Jan 2025',
    description: 'Built the Flutter candidate and recruiter apps of a job portal.',
  ),
  Experience(
    title: 'Software Engineer',
    organization: 'Ascomp Technologies Pvt. Ltd.',
    location: 'New Delhi',
    period: 'Oct 2021 – Aug 2023',
    description: 'Moved from Angular to Flutter and Node.js; full-stack work on B2B and field apps.',
  ),
];

const List<Experience> educationList = [
  Experience(
    title: 'B.Tech in Computer Science and Engineering',
    organization: 'Rawal Institute of Engineering and Technology',
    location: 'Faridabad',
    period: '2017 – 2021',
    description: 'CGPA 7.4',
  ),
];
