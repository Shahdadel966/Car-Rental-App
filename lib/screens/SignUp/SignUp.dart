// import 'package:flutter_application_1/screens/Login/Login.dart';
// import 'package:flutter_application_1/screens/SignUp/SignSuccess.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class Signup extends StatefulWidget {
//   const Signup({super.key});

//   @override
//   State<Signup> createState() => _SignupState();
// }

// class _SignupState extends State<Signup> {
//   final _formKey = GlobalKey<FormState>();

//   final nameController = TextEditingController();
//   final emailController = TextEditingController();
//   final phoneController = TextEditingController();
//   final passwordController = TextEditingController();
//   final confirmPasswordController = TextEditingController();

//   bool obscuretext = true;
//   bool confObscuretext = true;
//   bool isLoading = false;

// late final Future<void> googleSignInInitialization =
//     GoogleSignIn.instance.initialize();
//   @override
//   void dispose() {
//     nameController.dispose();
//     emailController.dispose();
//     phoneController.dispose();
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     super.dispose();
//   }

//   // Sign Up Function
//   Future<void> signUp() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     setState(() {
//       isLoading = true;
//     });

//     try {
//       // 1. Create account in Firebase Authentication
//       UserCredential userCredential = await FirebaseAuth.instance
//           .createUserWithEmailAndPassword(
//             email: emailController.text.trim(),
//             password: passwordController.text,
//           );

//       // 2. Get User UID
//       String uid = userCredential.user!.uid;

//       // 3. Save user information in Firestore
//       await FirebaseFirestore.instance.collection('users').doc(uid).set({
//         'fullName': nameController.text.trim(),
//         'phoneNumber': phoneController.text.trim(),
//         'email': emailController.text.trim(),
//         'isPhoneVerified': false,
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Account created successfully!'),
//           backgroundColor: Colors.green,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );

//       // Navigate to Home Page

//             Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(
//           builder: (context) => const Signsuccess(),
//         ),
//       );
//     } on FirebaseAuthException catch (e) {
//       // Authentication Errors
//       debugPrint('Authentication Error: ${e.code} - ${e.message}');

//       if (!mounted) return;

//       String message;

//       switch (e.code) {
//         case 'email-already-in-use':
//           message = 'This email is already registered.';
//           break;

//         case 'weak-password':
//           message = 'Password is too weak.';
//           break;

//         case 'invalid-email':
//           message = 'Please enter a valid email address.';
//           break;

//         case 'network-request-failed':
//           message = 'Please check your internet connection.';
//           break;

//         case 'too-many-requests':
//           message = 'Too many attempts. Please try again later.';
//           break;

//         default:
//           message = 'Unable to create account. Please try again.';
//       }

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } on FirebaseException catch (e) {
//       // Firestore Errors
//       debugPrint('Firestore Error: ${e.code} - ${e.message}');

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Unable to save your information. Please try again.'),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } catch (e) {
//       // Other Errors
//       debugPrint('Unexpected Error: $e');

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Something went wrong. Please try again.'),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }

 
// Future<void> signUpWithGoogle() async {
//   try {
//     setState(() {
//       isLoading = true;
//     });

//     // Initialize Google Sign-In
//     await googleSignInInitialization;

//     // Select Google account
//     final GoogleSignInAccount googleUser =
//         await GoogleSignIn.instance.authenticate();

//     // Get Google authentication
//     final GoogleSignInAuthentication googleAuth =
//         googleUser.authentication;

//     // Create Firebase credential
//     final credential = GoogleAuthProvider.credential(
//       idToken: googleAuth.idToken,
//     );

//     // Sign in with Firebase
//     final userCredential =
//         await FirebaseAuth.instance.signInWithCredential(credential);

//     final user = userCredential.user!;

//     // Save user data in Firestore
//     await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .set({
//       'fullName': user.displayName ?? '',
//       'email': user.email ?? '',
//       'phoneNumber': '',
//       'isPhoneVerified': false,
//       'createdAt': FieldValue.serverTimestamp(),
//     }, SetOptions(merge: true));

//     if (!mounted) return;

//     // Navigate to Home Page
//     // Navigator.pushReplacement(
//     //   context,
//     //   MaterialPageRoute(
//     //     builder: (context) => const HomePage(),
//     //   ),
//     // );

//   } on FirebaseAuthException catch (e) {
//     debugPrint('Firebase Auth Error: ${e.code}');

//     if (!mounted) return;

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Google Sign-In failed. Please try again.'),
//       ),
//     );

//   } catch (e) {
//     debugPrint('Google Sign-In Error: $e');

//     if (!mounted) return;

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Something went wrong. Please try again.'),
//       ),
//     );

//   } finally {
//     if (mounted) {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         padding: const EdgeInsets.only(),
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('image/Signup.jpg'),
//             fit: BoxFit.fill,
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 10),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const SizedBox(height: 150),

//                   const Text(
//                     'Create Account',
//                     style: TextStyle(
//                       color: Colors.black,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 23,
//                     ),
//                   ),

//                   const Text(
//                     'Join us and start your journey',
//                     style: TextStyle(fontWeight: FontWeight.w400),
//                   ),

//                   const SizedBox(height: 25),

//                   // Full Name
//                   Textfield(
//                     controller: nameController,
//                     keyboardtype: TextInputType.name,
//                     obscure: false,
//                     Text: 'Full Name',
//                     preicon: const Icon(Icons.person, color: Color(0xff191c63)),
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return 'Please enter your full name';
//                       }
//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 10),

//                   // Email
//                   Textfield(
//                     controller: emailController,
//                     keyboardtype: TextInputType.emailAddress,
//                     obscure: false,
//                     Text: 'Email Address',
//                     preicon: const Icon(
//                       Icons.email_outlined,
//                       color: Color(0xff191c63),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return 'Please enter your email';
//                       }

//                       final emailRegex = RegExp(
//                         r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
//                       );

//                       if (!emailRegex.hasMatch(value.trim())) {
//                         return 'Invalid email';
//                       }

//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 10),

//                   // Phone Number
//                   Textfield(
//                     controller: phoneController,
//                     keyboardtype: TextInputType.phone,
//                     obscure: false,
//                     Text: 'Phone Number',
//                     maxLength: 11,
//                     preicon: const Icon(Icons.phone, color: Color(0xff191c63)),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Please enter your phone number';
//                       }

//                       if (!RegExp(r'^[0-9]{11}$').hasMatch(value)) {
//                         return 'Phone number must be 11 digits';
//                       }

//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 10),

//                   // Password
//                   Textfield(
//                     controller: passwordController,
//                     keyboardtype: TextInputType.visiblePassword,
//                     obscure: obscuretext,
//                     Text: 'Password',
//                     preicon: const Icon(Icons.lock, color: Color(0xff191c63)),
//                     sufIcon: IconButton(
//                       onPressed: () {
//                         setState(() {
//                           obscuretext = !obscuretext;
//                         });
//                       },
//                       icon: Icon(
//                         obscuretext
//                             ? Icons.visibility_off_outlined
//                             : Icons.visibility,
//                         color: const Color(0xff191c63),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Please enter your password';
//                       }

//                       if (value.length < 8) {
//                         return 'Password must be at least 8 characters';
//                       }

//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 10),

//                   // Confirm Password
//                   Textfield(
//                     controller: confirmPasswordController,
//                     keyboardtype: TextInputType.visiblePassword,
//                     obscure: confObscuretext,
//                     Text: 'Confirm Password',
//                     preicon: const Icon(Icons.lock, color: Color(0xff191c63)),
//                     sufIcon: IconButton(
//                       onPressed: () {
//                         setState(() {
//                           confObscuretext = !confObscuretext;
//                         });
//                       },
//                       icon: Icon(
//                         confObscuretext
//                             ? Icons.visibility_off_outlined
//                             : Icons.visibility,
//                         color: const Color(0xff191c63),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Please confirm your password';
//                       }

//                       if (value != passwordController.text) {
//                         return 'Passwords do not match';
//                       }

//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 20),

//                   // Sign Up Button
//                   GestureDetector(
//                     onTap: isLoading ? null : signUp,
//                     child: Container(
//                       width: double.infinity,
//                       height: 40,
//                       decoration: BoxDecoration(
//                         color: const Color(0xff5126ab),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Center(
//                         child: isLoading
//                             ? const SizedBox(
//                                 width: 20,
//                                 height: 20,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2,
//                                 ),
//                               )
//                             : const Text(
//                                 'Sign Up',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 17,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 10),

//                   // OR
//                   const Row(
//                     children: [
//                       Expanded(
//                         flex: 2,
//                         child: Divider(
//                           height: 2,
//                           thickness: 1,
//                           color: Colors.grey,
//                         ),
//                       ),
//                       Expanded(child: Text('or', textAlign: TextAlign.center)),
//                       Expanded(
//                         flex: 2,
//                         child: Divider(
//                           height: 2,
//                           thickness: 1,
//                           color: Colors.grey,
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 10),

//                   // Google Sign In
//                   GestureDetector(
//                       // Add Google Sign-In logic here.
//                       onTap: isLoading ? null : signUpWithGoogle,
                   
//                     child: Container(
//                       width: double.infinity,
//                       height: 40,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(color: const Color(0xff5126ab)),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           ClipOval(
//                             child: Image.asset(
//                               'image/google.jpg',
//                               width: 30,
//                               height: 30,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           const Text(
//                             'Continue with Google',
//                             style: TextStyle(
//                               color: Color(0xff282154),
//                               fontSize: 17,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 8),

//                   // Login
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Text(
//                         'Already have an account?',
//                         style: TextStyle(fontWeight: FontWeight.w500),
//                       ),
//                       TextButton(
//                         style: TextButton.styleFrom(
//                           overlayColor: Colors.transparent,
//                           backgroundColor: Colors.transparent,
//                         ),
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (context) => Login()),
//                           );
//                         },
//                         child: const Text(
//                           'Log in',
//                           style: TextStyle(
//                             color: Color(0xff5126ab),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 15),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // Custom TextField
//   TextFormField Textfield({
//     required String Text,
//     required Widget preicon,
//     Widget? sufIcon,
//     required bool obscure,
//     required TextInputType keyboardtype,
//     required TextEditingController controller,
//     String? Function(String?)? validator,
//     int? maxLength,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardtype,
//       obscureText: obscure,
//       maxLength: maxLength,
//       validator: validator,

//       autovalidateMode: AutovalidateMode.onUserInteraction,

//       onChanged: (_) {
//         if (controller == passwordController ||
//             controller == confirmPasswordController) {
//           setState(() {});
//         }
//       },

//       decoration: InputDecoration(
//         hintText: Text,
//         counterText: '',
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
//         suffixIcon: sufIcon,
//         prefixIcon: preicon,
//         fillColor: const Color(0xfff4f0fe),
//         filled: true,
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: const BorderSide(color: Color(0xffd5c8f3)),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
// import 'package:flutter_application_1/screens/Login/login.dart';
import 'package:flutter_application_1/screens/Login/Login.dart';
import 'package:flutter_application_1/screens/SignUp/SignSuccess.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscuretext = true;
  bool confObscuretext = true;
  bool isLoading = false;

  late final Future<void> googleSignInInitialization =
      GoogleSignIn.instance.initialize();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> signUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      String uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fullName': nameController.text.trim(),
        'phoneNumber': phoneController.text.trim(),
        'email': emailController.text.trim(),
        'isPhoneVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const Signsuccess(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('Authentication Error: ${e.code} - ${e.message}');

      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;
        case 'weak-password':
          message = 'Password is too weak.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;
        default:
          message = 'Unable to create account. Please try again.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on FirebaseException catch (e) {
      debugPrint('Firestore Error: ${e.code} - ${e.message}');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save your information. Please try again.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint('Unexpected Error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> signUpWithGoogle() async {
    try {
      setState(() {
        isLoading = true;
      });

      await googleSignInInitialization;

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
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code}');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Google Sign-In failed. Please try again.'),
        ),
      );
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(),
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/image/Signup.jpg'),
            fit: BoxFit.fill,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 150),
                  const Text(
                    'Create Account',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 23,
                    ),
                  ),
                  const Text(
                    'Join us and start your journey',
                    style: TextStyle(fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 25),
                  textField(
                    controller: nameController,
                    keyboardtype: TextInputType.name,
                    obscure: false,
                    text: 'Full Name',
                    preicon: const Icon(
                      Icons.person,
                      color: Color(0xff191c63),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your full name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  textField(
                    controller: emailController,
                    keyboardtype: TextInputType.emailAddress,
                    obscure: false,
                    text: 'Email Address',
                    preicon: const Icon(
                      Icons.email_outlined,
                      color: Color(0xff191c63),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }

                      final emailRegex = RegExp(
                        r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
                      );

                      if (!emailRegex.hasMatch(value.trim())) {
                        return 'Invalid email';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  textField(
                    controller: phoneController,
                    keyboardtype: TextInputType.phone,
                    obscure: false,
                    text: 'Phone Number',
                    maxLength: 11,
                    preicon: const Icon(
                      Icons.phone,
                      color: Color(0xff191c63),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }

                      if (!RegExp(r'^[0-9]{11}$').hasMatch(value)) {
                        return 'Phone number must be 11 digits';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  textField(
                    controller: passwordController,
                    keyboardtype: TextInputType.visiblePassword,
                    obscure: obscuretext,
                    text: 'Password',
                    preicon: const Icon(
                      Icons.lock,
                      color: Color(0xff191c63),
                    ),
                    sufIcon: IconButton(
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }

                      if (value.length < 8) {
                        return 'Password must be at least 8 characters';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  textField(
                    controller: confirmPasswordController,
                    keyboardtype: TextInputType.visiblePassword,
                    obscure: confObscuretext,
                    text: 'Confirm Password',
                    preicon: const Icon(
                      Icons.lock,
                      color: Color(0xff191c63),
                    ),
                    sufIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          confObscuretext = !confObscuretext;
                        });
                      },
                      icon: Icon(
                        confObscuretext
                            ? Icons.visibility_off_outlined
                            : Icons.visibility,
                        color: const Color(0xff191c63),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }

                      if (value != passwordController.text) {
                        return 'Passwords do not match';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: isLoading ? null : signUp,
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
                                'Sign Up',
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
                    onTap: isLoading ? null : signUpWithGoogle,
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
                        'Already have an account?',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          overlayColor: Colors.transparent,
                          backgroundColor: Colors.transparent,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Login(),
                            ),
                          );
                        },
                        child: const Text(
                          'Log in',
                          style: TextStyle(
                            color: Color(0xff5126ab),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextFormField textField({
    required String text,
    required Widget preicon,
    Widget? sufIcon,
    required bool obscure,
    required TextInputType keyboardtype,
    required TextEditingController controller,
    String? Function(String?)? validator,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardtype,
      obscureText: obscure,
      maxLength: maxLength,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onChanged: (_) {
        if (controller == passwordController ||
            controller == confirmPasswordController) {
          setState(() {});
        }
      },
      decoration: InputDecoration(
        hintText: text,
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        suffixIcon: sufIcon,
        prefixIcon: preicon,
        fillColor: const Color(0xfff4f0fe),
        filled: true,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(
            color: Color(0xffd5c8f3),
          ),
        ),
      ),
    );
  }
}
