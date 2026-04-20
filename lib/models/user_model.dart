class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  //from firebase user
  factory UserModel.fromFirebase(dynamic user) {
    return UserModel(
      uid: user.uid as String,
      email: user.email as String? ?? '',
      displayName: user.displayName as String?,
      photoUrl: user.photoURL as String?,
    );
  }

  //To firstore
  Map<String,dynamic>toMap(){
    return{
      'uid':uid,
      'email':email,
      'displayName':displayName,
      'photoUrl':photoUrl,
    };
  }
}
