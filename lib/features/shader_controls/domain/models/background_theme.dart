enum BackgroundTheme {
  jungle('assets/jungle.png', 'Jungle', '🌲'),
  desert('assets/dessert.png', 'Desert', '🏜️'),
  city('assets/city.png', 'City', '🏙️'),
  mountains('assets/mountains.png', 'Mountains', '⛰️');
  
  const BackgroundTheme(this.assetPath, this.displayName, this.emoji);
  final String assetPath;
  final String displayName;
  final String emoji;
}