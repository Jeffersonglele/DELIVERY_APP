import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

import '../config/app_color.dart' as app_color;
import '../widgets/custom_text_field.dart';
import '../services/auth_service.dart';
import '../models/provider_model.dart';
import 'home.dart' as home_page;

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  SignupPageState createState() => SignupPageState();
}

class SignupPageState extends State<SignupPage> {
  // Contrôleurs pour les champs du formulaire
  final TextEditingController nom = TextEditingController();
  final TextEditingController prenom = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController telephone = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();
  final TextEditingController entreprise = TextEditingController();
  final TextEditingController localisation = TextEditingController();
  final TextEditingController description = TextEditingController();

  String? selectedSexe;
  bool loading = false;
  String? errorMsg;

  @override
  void dispose() {
    nom.dispose();
    prenom.dispose();
    email.dispose();
    telephone.dispose();
    password.dispose();
    confirmPassword.dispose();
    entreprise.dispose();
    localisation.dispose();
    description.dispose();
    super.dispose();
  }

  void registerUser() async {
    // Nettoyer les champs
    String nomText = nom.text.trim();
    String prenomText = prenom.text.trim();
    String emailText = email.text.trim();
    String telephoneText = telephone.text.trim();
    String passwordText = password.text.trim();
    String confirmPasswordText = confirmPassword.text.trim();
    String entrepriseText = entreprise.text.trim();
    String localisationText = localisation.text.trim();
    String descriptionText = description.text.trim();

    // Debug prints
    print("Nom: '$nomText'");
    print("Prenom: '$prenomText'");
    print("Email: '$emailText'");
    print("Téléphone: '$telephoneText'");
    print("Entreprise: '$entrepriseText'");
    print("Password: '$passwordText'");
    print("Confirm Password: '$confirmPasswordText'");
    print("Sexe: '$selectedSexe'");

    // Vérification des champs
    if (nomText.isEmpty ||
        prenomText.isEmpty ||
        emailText.isEmpty ||
        telephoneText.isEmpty ||
        passwordText.isEmpty ||
        confirmPasswordText.isEmpty ||
        entrepriseText.isEmpty ||
        confirmPasswordText.isEmpty ||
        selectedSexe == null) {
      setState(() => errorMsg = "Tous les champs sont requis");
      return;
    }

    if (passwordText != confirmPasswordText) {
      setState(() => errorMsg = "Les mots de passe ne correspondent pas");
      return;
    }

    setState(() {
      loading = true;
      errorMsg = null;
    });

    try {
      // Validation des champs requis
      if (telephoneText.isEmpty) {
        setState(() {
          loading = false;
          errorMsg = 'Veuillez entrer un numéro de téléphone';
        });
        return;
      }

      final resp = await ProviderApiService.register(
        nom: nomText,
        prenom: prenomText,
        email: emailText,
        telephone: telephoneText,
        sexe: selectedSexe!,
        password: passwordText,
        entreprise: entrepriseText,
        localisation: localisationText,
        description: descriptionText,
      );

      print("API Response: $resp");

      setState(() => loading = false);

      if (resp["success"] == true) {
        // Créer l'objet utilisateur à partir de la réponse
        if (resp["data"] != null) {
          print(
            'Données utilisateur reçues (inscription): ${resp["data"]}',
          ); // Debug
          final user = ProviderModel.fromJson(resp["data"]);
          // Définir l'utilisateur dans AuthService
          final authService = Provider.of<AuthService>(context, listen: false);
          final token = resp["token"]; // Supposons que l'API retourne un token
          authService.setUser(ProviderModel.fromJson(resp["data"]), token);
          print(
            'Utilisateur défini dans AuthService (inscription): ${authService.currentUser}',
          ); // Debug
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const home_page.HomePage()),
        );
      } else {
        setState(() => errorMsg = resp["message"] ?? "Erreur inconnue");
      }
    } catch (e) {
      print("API Error: $e");
      setState(() {
        loading = false;
        errorMsg = "Erreur serveur, veuillez réessayer";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const BackButton(),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // IMAGE + ANIMATION
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.3,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    right: 0,
                    child: Image.asset("assets/images/bg.png", width: 190),
                  ),
                  Positioned(
                    right: 0,
                    child: Hero(
                      tag: "bikeAnimation",
                      child: Image.asset(
                        "assets/images/provider.png",
                        width: 250,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // FORMULAIRE
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Create Account",
                    style: GoogleFonts.sora(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: app_color.AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Sign up to get started!",
                    style: GoogleFonts.sora(
                      fontSize: 16,
                      color: app_color.AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (errorMsg != null)
                    Text(errorMsg!, style: const TextStyle(color: Colors.red)),

                  CustomTextField(
                    controller: nom,
                    label: "Nom",
                    prefixIcon: Icons.person,
                  ),
                  const SizedBox(height: 15),
                  CustomTextField(
                    controller: prenom,
                    label: "Prénom",
                    prefixIcon: Icons.person_2,
                  ),
                  const SizedBox(height: 15),
                  CustomTextField(
                    controller: email,
                    label: "Email",
                    prefixIcon: Icons.email,
                  ),
                  const SizedBox(height: 15),

                  // Dropdown pour le sexe
                  DropdownButtonFormField<String>(
                    value: selectedSexe,
                    decoration: InputDecoration(
                      labelText: "Sexe",
                      prefixIcon: const Icon(Icons.people),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "Masculin",
                        child: Text("Masculin"),
                      ),
                      DropdownMenuItem(
                        value: "Féminin",
                        child: Text("Féminin"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedSexe = value;
                      });
                    },
                  ),
                  const SizedBox(height: 15),

                  // Champs supplémentaires
                  CustomTextField(
                    controller: telephone,
                    label: "Téléphone",
                    prefixIcon: Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 15),

                  CustomTextField(
                    controller: entreprise,
                    label: "Entreprise",
                    prefixIcon: Icons.business,
                  ),
                  const SizedBox(height: 15),

                  CustomTextField(
                    controller: localisation,
                    label: "Localisation",
                    prefixIcon: Icons.location_on,
                  ),
                  const SizedBox(height: 15),

                  CustomTextField(
                    controller: description,
                    label: "Description",
                    prefixIcon: Icons.description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 15),

                  // Champ mot de passe
                  CustomTextField(
                    controller: password,
                    label: "Mot de passe",
                    prefixIcon: Icons.lock,
                    isPassword: true,
                  ),
                  const SizedBox(height: 15),
                  CustomTextField(
                    controller: confirmPassword,
                    label: "Confirmer mot de passe",
                    prefixIcon: Icons.lock,
                    isPassword: true,
                  ),
                  const SizedBox(height: 20),
                  loading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: registerUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: app_color.AppColors.buttonYellow,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: Text(
                            "S'inscrire",
                            style: GoogleFonts.sora(
                              color: Colors.black,
                              fontSize: 18,
                            ),
                          ),
                        ),
                  const SizedBox(height: 10),
                  Text(
                    "Already have an account? Log in",
                    style: GoogleFonts.sora(
                      fontSize: 16,
                      color: app_color.AppColors.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
