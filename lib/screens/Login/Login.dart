
// import 'package:flutter_application_1/screens/Login/Login.dart';
// import 'package:flutter_application_1/screens/SignUp/SignSuccess.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:google_sign_in/google_sign_in.dart';

// class Login extends StatefulWidget {
//   const Login({super.key});

//   @override
//   State<Login> createState() => _LoginState();
// }

// class _LoginState extends State<Login> {
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();

//   bool obscuretext = true;
//   bool isLoading = false;

//   @override
//   void dispose() {
//     emailController.dispose();
//     passwordController.dispose();
//     super.dispose();
//   }

//   // Email and Password Login
//   Future<void> loginWithEmail() async {
//     if (emailController.text.trim().isEmpty ||
//         passwordController.text.isEmpty) {
//       showMessage('Please enter your email and password.');
//       return;
//     }

//     setState(() {
//       isLoading = true;
//     });

//     try {
//       await FirebaseAuth.instance.signInWithEmailAndPassword(
//         email: emailController.text.trim(),
//         password: passwordController.text,
//       );

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Logged in successfully!'),
//           backgroundColor: Colors.green,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );

//       // Navigate to Home Page here when HomePage is ready.
//  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>Loginsuccess()));
//     } on FirebaseAuthException catch (e) {
//       debugPrint('Login Error: ${e.code} - ${e.message}');

//       if (!mounted) return;

//       String message;

//       switch (e.code) {
//         case 'user-not-found':
//           message = 'No account found with this email.';
//           break;

//         case 'wrong-password':
//         case 'invalid-credential':
//           message = 'Incorrect email or password.';
//           break;

//         case 'invalid-email':
//           message = 'Please enter a valid email address.';
//           break;

//         case 'user-disabled':
//           message = 'This account has been disabled.';
//           break;

//         case 'network-request-failed':
//           message = 'Please check your internet connection.';
//           break;

//         case 'too-many-requests':
//           message = 'Too many attempts. Please try again later.';
//           break;

//         default:
//           message = 'Unable to login. Please try again.';
//       }

//       showMessage(message);

//     } catch (e) {
//       debugPrint('Login Error: $e');

//       if (!mounted) return;

//       showMessage('Something went wrong. Please try again.');

//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }

//   // Google Login
//   Future<void> loginWithGoogle() async {
//     setState(() {
//       isLoading = true;
//     });

//     try {
//       // Select Google account
//       final GoogleSignInAccount googleUser =
//           await GoogleSignIn.instance.authenticate();

//       // Get Google authentication
//       final GoogleSignInAuthentication googleAuth =
//           googleUser.authentication;

//       // Create Firebase credential
//       final credential = GoogleAuthProvider.credential(
//         idToken: googleAuth.idToken,
//       );

//       // Sign in with Firebase
//       final userCredential =
//           await FirebaseAuth.instance.signInWithCredential(credential);

//       final user = userCredential.user!;

//       // Save user data in Firestore
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .set({
//         'fullName': user.displayName ?? '',
//         'email': user.email ?? '',
//         'phoneNumber': '',
//         'isPhoneVerified': false,
//         'lastLoginAt': FieldValue.serverTimestamp(),
//       }, SetOptions(merge: true));

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Logged in successfully with Google!'),
//           backgroundColor: Colors.green,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );

//       // Navigate to Home Page here when HomePage is ready.

//     } on FirebaseAuthException catch (e) {
//       debugPrint('Google Firebase Error: ${e.code} - ${e.message}');

//       if (!mounted) return;

//       showMessage('Google login failed. Please try again.');

//     } catch (e) {
//       debugPrint('Google Login Error: $e');

//       if (!mounted) return;

//       showMessage('Google login failed. Please try again.');

//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }

//   // Show Message
//   void showMessage(String message) {
//     if (!mounted) return;

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         child: Container(
//           decoration: const BoxDecoration(
//             image: DecorationImage(
//               image: AssetImage('image/Login.jpg'),
//               fit: BoxFit.fill,
//             ),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text(
//                 "Welcome Back!",
//                 style: TextStyle(
//                   color: Colors.black,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 23,
//                 ),
//               ),

//               const Text(
//                 'Log in to your account',
//                 style: TextStyle(fontWeight: FontWeight.w400),
//               ),

//               const SizedBox(height: 50),

//               // Email
//               Textfield(
//                 controller: emailController,
//                 obscure: false,
//                 hint: 'Email Address',
//                 keyboardType: TextInputType.emailAddress,
//                 preicon: const Icon(
//                   Icons.email_outlined,
//                   color: Color(0xff191c63),
//                 ),
//               ),

//               const SizedBox(height: 10),

//               // Password
//               Textfield(
//                 controller: passwordController,
//                 obscure: obscuretext,
//                 hint: 'Password',
//                 preicon: const Icon(
//                   Icons.lock,
//                   color: Color(0xff191c63),
//                 ),
//                 sufIcon: IconButton(
//                   hoverColor: Colors.transparent,
//                   highlightColor: Colors.transparent,
//                   onPressed: () {
//                     setState(() {
//                       obscuretext = !obscuretext;
//                     });
//                   },
//                   icon: Icon(
//                     obscuretext
//                         ? Icons.visibility_off_outlined
//                         : Icons.visibility,
//                     color: const Color(0xff191c63),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 20),

//               // Login Button
//               GestureDetector(
//                 onTap: isLoading ? null : loginWithEmail,
//                 child: Container(
//                   width: double.infinity,
//                   height: 40,
//                   decoration: BoxDecoration(
//                     color: const Color(0xff5126ab),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Center(
//                     child: isLoading
//                         ? const SizedBox(
//                             width: 20,
//                             height: 20,
//                             child: CircularProgressIndicator(
//                               color: Colors.white,
//                               strokeWidth: 2,
//                             ),
//                           )
//                         : const Text(
//                             'Log in',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 17,
//                             ),
//                           ),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 10),

//               // OR
//               const Row(
//                 children: [
//                   Expanded(
//                     flex: 2,
//                     child: Divider(
//                       height: 2,
//                       thickness: 1,
//                       color: Colors.grey,
//                     ),
//                   ),
//                   Expanded(
//                     flex: 1,
//                     child: Text(
//                       'or',
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                   Expanded(
//                     flex: 2,
//                     child: Divider(
//                       height: 2,
//                       thickness: 1,
//                       color: Colors.grey,
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 10),

//               // Google Login Button
//               GestureDetector(
//                 onTap: isLoading ? null : loginWithGoogle,
//                 child: Container(
//                   width: double.infinity,
//                   height: 40,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(
//                       color: const Color(0xff5126ab),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       ClipOval(
//                         child: Image.asset(
//                           'image/google.jpg',
//                           width: 30,
//                           height: 30,
//                           fit: BoxFit.cover,
//                         ),
//                       ),

//                       const SizedBox(width: 10),

//                       const Text(
//                         'Continue with Google',
//                         style: TextStyle(
//                           color: Color(0xff282154),
//                           fontSize: 17,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 8),

//               // Sign Up
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Text(
//                     'Don\'t have an account?',
//                     style: TextStyle(fontWeight: FontWeight.w500),
//                   ),

//                   TextButton(
//                     style: TextButton.styleFrom(
//                       overlayColor: Colors.transparent,
//                       backgroundColor: Colors.transparent,
//                     ),
//                     onPressed: isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => const Signup(),
//                               ),
//                             );
//                           },
//                     child: const Text(
//                       'Sign Up',
//                       style: TextStyle(
//                         color: Color(0xff5126ab),
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 120),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // Custom TextField
//   Widget Textfield({
//     required TextEditingController controller,
//     required String hint,
//     required Widget preicon,
//     Widget? sufIcon,
//     required bool obscure,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscure,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         hintText: hint,
//         border: const OutlineInputBorder(
//           borderRadius: BorderRadius.all(Radius.circular(20)),
//         ),
//         suffixIcon: sufIcon,
//         prefixIcon: preicon,
//         fillColor: const Color(0xfff4f0fe),
//         filled: true,
//         enabledBorder: const OutlineInputBorder(
//           borderRadius: BorderRadius.all(Radius.circular(20)),
//           borderSide: BorderSide(
//             color: Color(0xffd5c8f3),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_application_1/screens/SignUp/SignUp.dart';
// import 'package:flutter_application_1/screens/SignUp/SignSuccess.dart';
import 'package:flutter_application_1/screens/home_screen.dart';
class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscuretext = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loginWithEmail() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage('Please enter your email and password.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged in successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) => const HomeScreen(),
  ),
);
    } on FirebaseAuthException catch (e) {
      debugPrint('Login Error: ${e.code} - ${e.message}');

      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;
        default:
          message = 'Unable to login. Please try again.';
      }

      showMessage(message);
    } catch (e) {
      debugPrint('Login Error: $e');

      if (!mounted) return;

      showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> loginWithGoogle() async {
    setState(() {
      isLoading = true;
    });

    try {
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      final GoogleSignInAuthentication googleAuth =
          googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      final user = userCredential.user!;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
        'phoneNumber': '',
        'isPhoneVerified': false,
        'lastLoginAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged in successfully with Google!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('Google Firebase Error: ${e.code} - ${e.message}');

      if (!mounted) return;

      showMessage('Google login failed. Please try again.');
    } catch (e) {
      debugPrint('Google Login Error: $e');

      if (!mounted) return;

      showMessage('Google login failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/image/Login.jpg'),
              fit: BoxFit.fill,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Welcome Back!",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 23,
                ),
              ),
              const Text(
                'Log in to your account',
                style: TextStyle(fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 50),
              textField(
                controller: emailController,
                obscure: false,
                hint: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                preicon: const Icon(
                  Icons.email_outlined,
                  color: Color(0xff191c63),
                ),
              ),
              const SizedBox(height: 10),
              textField(
                controller: passwordController,
                obscure: obscuretext,
                hint: 'Password',
                preicon: const Icon(
                  Icons.lock,
                  color: Color(0xff191c63),
                ),
                sufIcon: IconButton(
                  hoverColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onPressed: () {
                    setState(() {
                      obscuretext = !obscuretext;
                    });
                  },
                  icon: Icon(
                    obscuretext
                        ? Icons.visibility_off_outlined
                        : Icons.visibility,
                    color: const Color(0xff191c63),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: isLoading ? null : loginWithEmail,
                child: Container(
                  width: double.infinity,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xff5126ab),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Log in',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Divider(
                      height: 2,
                      thickness: 1,
                      color: Colors.grey,
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      'or',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Divider(
                      height: 2,
                      thickness: 1,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: isLoading ? null : loginWithGoogle,
                child: Container(
                  width: double.infinity,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xff5126ab),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/image/google.jpg',
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Continue with Google',
                        style: TextStyle(
                          color: Color(0xff282154),
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Don\'t have an account?',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      overlayColor: Colors.transparent,
                      backgroundColor: Colors.transparent,
                    ),
                    onPressed: isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Signup(),
                              ),
                            );
                          },
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(
                        color: Color(0xff5126ab),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget textField({
    required TextEditingController controller,
    required String hint,
    required Widget preicon,
    Widget? sufIcon,
    required bool obscure,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        suffixIcon: sufIcon,
        prefixIcon: preicon,
        fillColor: const Color(0xfff4f0fe),
        filled: true,
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          borderSide: BorderSide(
            color: Color(0xffd5c8f3),
          ),
        ),
      ),
    );
  }
}

