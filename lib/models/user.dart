class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? photoURL;
  final DateTime joinedDate;
  final List<String> favoriteGenres;

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoURL,
    required this.joinedDate,
    this.favoriteGenres = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'joinedDate': joinedDate.millisecondsSinceEpoch,
      'favoriteGenres': favoriteGenres,
    };
  }

  static AppUser fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'],
      email: map['email'],
      displayName: map['displayName'],
      photoURL: map['photoURL'],
      joinedDate: DateTime.fromMillisecondsSinceEpoch(map['joinedDate']),
      favoriteGenres: List<String>.from(map['favoriteGenres'] ?? []),
    );
  }
}