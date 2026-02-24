// Bug types available in the app
enum BugType {
  spider('Spider', '🕷️', false, 'spider'),
  cockroach('Cockroach', '🪳', false, 'cockroach'),
  beetle('Beetle', '🐞', false, 'beetle'),
  ladybug('Ladybug', '🐛', false, 'ladybug'),
  bee('Bee', '🐝', true, 'bee'),
  scorpion('Scorpion', '🦂', true, 'scorpion'),
  centipede('Centipede', '🦟', true, 'centipede'),
  ant('Ant', '🐜', true, 'ant');

  const BugType(this.displayName, this.emoji, this.isPremium, this.unityPrefabName);

  final String displayName;
  final String emoji;
  final bool isPremium;
  final String unityPrefabName;
}

// Crawl behavior modes
enum CrawlMode {
  static_('Static'),   // Bug stays in one spot
  crawl('Crawl'),      // Bug crawls around face
  attack('Attack');    // Multiple bugs swarm

  const CrawlMode(this.displayName);
  final String displayName;
}

// Anchor points on face
enum FaceAnchor {
  topHead,
  forehead,
  noseTop,
  noseTip,
  leftCheek,
  rightCheek,
  leftEye,
  rightEye,
  chin,
  random,  // Random position on face
}
