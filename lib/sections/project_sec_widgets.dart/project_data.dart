// lib/sections/project_sec_widgets.dart/project_data.dart

class ProjectItem {
  final String title;
  final String subtitle;
  final String description;
  final List<String> highlights;
  final List<String> techStack;
  final String link;
  final String linkLabel;

  const ProjectItem({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.highlights,
    required this.techStack,
    this.link = '',
    this.linkLabel = 'View Project',
  });
}

const List<ProjectItem> projects = [
  ProjectItem(
    title: 'Vet Management App',
    subtitle: 'Freelance • Google Play Testing',
    description:
        'A large, role-based Flutter app with 4 user roles for veterinary clinics, designed for busy vets and non-technical helpers.',
    highlights: [
      'Implemented BLoC with Clean Architecture for core features and integrated REST APIs using Dio.',
      'Built reusable role-based dashboards, case & task management, clinic operations (inventory, helpers, billing), and all doctor-role screens.',
      'Worked directly with a non-technical client to turn detailed requirements into a simple, user-centric interface.',
    ],
    techStack: ['Flutter', 'BLoC', 'Clean Architecture', 'Dio', 'REST APIs'],
    link: 'https://play.google.com/store/apps/details?id=com.vetappindia.vetaxis',
    linkLabel: 'View on Play Store',
  ),
  ProjectItem(
    title: 'Veerangana',
    subtitle: "Women's Safety App • Live on Play Store",
    description:
        'A responsive Flutter safety application deployed on the Google Play Store for immediate emergency assistance.',
    highlights: [
      'Developed and deployed the production app on Google Play Store with AI-assisted support.',
      'Implemented live location sharing, panic mode, and quick access to emergency contacts.',
    ],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Gemini', 'GPS'],
    link:
        'https://play.google.com/store/apps/details?id=com.lucky.veerangana&pcampaignid=web_share',
    linkLabel: 'View on Play Store',
  ),
  ProjectItem(
    title: 'WeTravel',
    subtitle: 'AI Group Travel Platform • Team Project',
    description:
        'Collaborative trip-planning platform featuring group chat, polls, expense splitting, and AI-assisted travel workflows.',
    highlights: [
      'Designed wireframes and UI screens, and built the Flutter frontend using BLoC architecture.',
      'Implemented OAuth authentication, added Node.js & Express backend routes, and tested APIs with Postman.',
    ],
    techStack: ['Flutter', 'BLoC', 'Node.js', 'Express.js', 'OAuth', 'Postman'],
    link: 'https://github.com/ansh5922/wetravel',
    linkLabel: 'View on GitHub',
  ),
  ProjectItem(
    title: 'ShilpKaar',
    subtitle: 'Smart India Hackathon 2026',
    description:
        'Voice-first, offline-aware Flutter marketplace app helping artisans list products quickly under tight deadlines.',
    highlights: [
      'Built the Flutter frontend with a textured, visually rich UI and simple UX usable even by low-literacy users.',
      'Integrated Flutter TTS to read product listings back aloud for effortless navigation.',
    ],
    techStack: ['Flutter', 'Dart', 'Flutter TTS', 'Offline-Aware'],
    link: 'https://github.com/rashimeena/ShilpKar',
    linkLabel: 'View on GitHub',
  ),
  ProjectItem(
    title: 'Supplify',
    subtitle: 'Inventory Tracker App',
    description:
        'Cross-platform inventory tracker built for structured product management, stock monitoring, and visual analytics.',
    highlights: [
      'Developed full CRUD operations with category-based organization across platforms.',
      'Integrated real-time Firebase Firestore synchronization alongside analytics graphs.',
    ],
    techStack: ['Flutter', 'Firebase Firestore', 'Charts', 'CRUD'],
    link: 'https://github.com/rashimeena/supplify',
    linkLabel: 'View on GitHub',
  ),
  ProjectItem(
    title: 'Note-It',
    subtitle: 'Note-Taking Web App • In Progress',
    description:
        'Full-stack note-taking web application engineered for fast organization and reliable note persistence.',
    highlights: [
      'Building end-to-end CRUD functionality using MongoDB, Express.js, React, and Node.js.',
    ],
    techStack: ['MongoDB', 'Express.js', 'React', 'Node.js', 'MERN Stack'],
  ),
  ProjectItem(
    title: 'Training & Placement Cell App',
    subtitle: 'Campus Student & Coordinator App',
    description:
        'Flutter-based Student & Coordinator application developed to improve campus placement usability and performance.',
    highlights: [
      'Developed core features and optimized responsive UI/UX layouts across mobile screen sizes.',
      'Improved app performance by refactoring UI components and reducing unnecessary widget rebuilds.',
    ],
    techStack: ['Flutter', 'REST APIs', 'UI/UX', 'Responsive Design'],
  ),
  ProjectItem(
    title: 'Portfolio Website',
    subtitle: 'Personal Portfolio • Flutter Web',
    description:
        'Personal portfolio built with Flutter Web showcasing projects, technical skills, and interactive animations.',
    highlights: [
      'Built a high-FPS CustomPainter hero background with continuous binary/Flutter code streams and cursor distortion.',
      'Designed a responsive dark-neon interface with smooth section navigation and contact service integration.',
    ],
    techStack: ['Flutter Web', 'CustomPainter', 'Responsive UI'],
    link: 'https://portfolio-eight-gamma-ct2w2b9au4.vercel.app/',
    linkLabel: 'View Live Site',
  ),
];
