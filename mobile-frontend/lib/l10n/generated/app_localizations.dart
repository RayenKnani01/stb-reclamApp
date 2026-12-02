import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'STB ReclamApp'**
  String get appName;

  /// No description provided for @bankName.
  ///
  /// In fr, this message translates to:
  /// **'Société Tunisienne de Banque'**
  String get bankName;

  /// No description provided for @systemSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Système de Réclamations Clients'**
  String get systemSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @loginWelcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur votre espace STB'**
  String get loginWelcome;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Email requis'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get emailInvalid;

  /// No description provided for @passwordMinLength.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get passwordMinLength;

  /// No description provided for @login.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get login;

  /// No description provided for @biometricLogin.
  ///
  /// In fr, this message translates to:
  /// **'Connexion biométrique'**
  String get biometricLogin;

  /// No description provided for @notRegistered.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore inscrit ? '**
  String get notRegistered;

  /// No description provided for @register.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get register;

  /// No description provided for @stepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {step}/3'**
  String stepOf(int step);

  /// No description provided for @cinLengthError.
  ///
  /// In fr, this message translates to:
  /// **'CIN doit contenir 8 chiffres'**
  String get cinLengthError;

  /// No description provided for @numCompteRequired.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de compte requis'**
  String get numCompteRequired;

  /// No description provided for @fullNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet requis (min 3 caractères)'**
  String get fullNameRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone invalide (ex: +21612345678)'**
  String get phoneInvalid;

  /// No description provided for @passwordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordMismatch;

  /// No description provided for @personalInfoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations Personnelles'**
  String get personalInfoTitle;

  /// No description provided for @personalInfoSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez vos informations bancaires'**
  String get personalInfoSubtitle;

  /// No description provided for @cin.
  ///
  /// In fr, this message translates to:
  /// **'CIN'**
  String get cin;

  /// No description provided for @numCompteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de compte bancaire'**
  String get numCompteLabel;

  /// No description provided for @fullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullName;

  /// No description provided for @contactInfoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations de Contact'**
  String get contactInfoTitle;

  /// No description provided for @contactInfoSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment vous joindre'**
  String get contactInfoSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email'**
  String get emailAddress;

  /// No description provided for @phoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (+216 12345678)'**
  String get phoneLabel;

  /// No description provided for @securityTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité du Compte'**
  String get securityTitle;

  /// No description provided for @securitySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un mot de passe fort'**
  String get securitySubtitle;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer mot de passe'**
  String get confirmPassword;

  /// No description provided for @passwordHint.
  ///
  /// In fr, this message translates to:
  /// **'Minimum 8 caractères, incluant majuscules et chiffres'**
  String get passwordHint;

  /// No description provided for @previous.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer le compte'**
  String get createAccount;

  /// No description provided for @verificationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérification'**
  String get verificationTitle;

  /// No description provided for @checkEmailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre email'**
  String get checkEmailTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé à'**
  String get codeSentTo;

  /// No description provided for @enter6Digits.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer les 6 chiffres du code'**
  String get enter6Digits;

  /// No description provided for @verifyCode.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier le code'**
  String get verifyCode;

  /// No description provided for @codeNotReceived.
  ///
  /// In fr, this message translates to:
  /// **'Code non reçu?'**
  String get codeNotReceived;

  /// No description provided for @resend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer'**
  String get resend;

  /// No description provided for @resendCountdown.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer ({seconds}s)'**
  String resendCountdown(int seconds);

  /// No description provided for @otpExpiryInfo.
  ///
  /// In fr, this message translates to:
  /// **'Le code expire après 5 minutes. Vérifiez vos spams.'**
  String get otpExpiryInfo;

  /// No description provided for @accountVerifiedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Compte vérifié! Vous pouvez maintenant vous connecter'**
  String get accountVerifiedSuccess;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotPasswordTitle;

  /// No description provided for @resetPasswordHeading.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser le mot de passe'**
  String get resetPasswordHeading;

  /// No description provided for @resetPasswordDesc.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre email STB. Nous vous enverrons un code pour réinitialiser votre mot de passe.'**
  String get resetPasswordDesc;

  /// No description provided for @sendCode.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get sendCode;

  /// No description provided for @newPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPasswordTitle;

  /// No description provided for @codeSentToEmail.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé à {email}'**
  String codeSentToEmail(String email);

  /// No description provided for @codeReceivedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code reçu par email'**
  String get codeReceivedLabel;

  /// No description provided for @code6DigitsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres requis'**
  String get code6DigitsRequired;

  /// No description provided for @newPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPasswordLabel;

  /// No description provided for @passwordComplexity.
  ///
  /// In fr, this message translates to:
  /// **'Majuscule, chiffre et caractère spécial requis'**
  String get passwordComplexity;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPasswordLabel;

  /// No description provided for @resetButton.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get resetButton;

  /// No description provided for @greetingMorning.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour 🌅'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'Bon après-midi ☀️'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir 🌙'**
  String get greetingEvening;

  /// No description provided for @defaultUser.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get defaultUser;

  /// No description provided for @quickActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions rapides'**
  String get quickActions;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get seeAll;

  /// No description provided for @recentClaims.
  ///
  /// In fr, this message translates to:
  /// **'Réclamations récentes'**
  String get recentClaims;

  /// No description provided for @newClaimAction.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle\nréclamation'**
  String get newClaimAction;

  /// No description provided for @myClaimsAction.
  ///
  /// In fr, this message translates to:
  /// **'Mes\nréclamations'**
  String get myClaimsAction;

  /// No description provided for @virtualAssistantAction.
  ///
  /// In fr, this message translates to:
  /// **'Assistant\nvirtuel'**
  String get virtualAssistantAction;

  /// No description provided for @settingsAction.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsAction;

  /// No description provided for @pendingStat.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get pendingStat;

  /// No description provided for @inProgressStat.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get inProgressStat;

  /// No description provided for @resolvedStat.
  ///
  /// In fr, this message translates to:
  /// **'Résolues'**
  String get resolvedStat;

  /// No description provided for @noClaimsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réclamation'**
  String get noClaimsTitle;

  /// No description provided for @noClaimsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commencez par créer votre première réclamation'**
  String get noClaimsMessage;

  /// No description provided for @newClaimFab.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle réclamation'**
  String get newClaimFab;

  /// No description provided for @noTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sans titre'**
  String get noTitle;

  /// No description provided for @myClaimsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes Réclamations'**
  String get myClaimsTitle;

  /// No description provided for @filterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filterAll;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher par titre ou référence...'**
  String get searchHint;

  /// No description provided for @noResultsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Essayez de modifier vos critères de recherche'**
  String get noResultsMessage;

  /// No description provided for @createClaimAction.
  ///
  /// In fr, this message translates to:
  /// **'Créer une réclamation'**
  String get createClaimAction;

  /// No description provided for @minutesAgo.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count}m'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count}h'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count}j'**
  String daysAgo(int count);

  /// No description provided for @reference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get reference;

  /// No description provided for @submissionDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de soumission'**
  String get submissionDate;

  /// No description provided for @category.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get category;

  /// No description provided for @priority.
  ///
  /// In fr, this message translates to:
  /// **'Priorité'**
  String get priority;

  /// No description provided for @priorityAutoDetected.
  ///
  /// In fr, this message translates to:
  /// **'La catégorie et la priorité sont déterminées automatiquement par notre IA selon le contenu de votre réclamation et ne peuvent pas être modifiées manuellement.'**
  String get priorityAutoDetected;

  /// No description provided for @slaTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi du délai (SLA)'**
  String get slaTracking;

  /// No description provided for @processingTime.
  ///
  /// In fr, this message translates to:
  /// **'Délai de traitement'**
  String get processingTime;

  /// No description provided for @completed.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get completed;

  /// No description provided for @deadlinePassed.
  ///
  /// In fr, this message translates to:
  /// **'Délai dépassé'**
  String get deadlinePassed;

  /// No description provided for @daysRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{count} j restant'**
  String daysRemaining(int count);

  /// No description provided for @hoursRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{count} h restant'**
  String hoursRemaining(int count);

  /// No description provided for @workflow.
  ///
  /// In fr, this message translates to:
  /// **'Workflow'**
  String get workflow;

  /// No description provided for @attachments.
  ///
  /// In fr, this message translates to:
  /// **'Pièces jointes'**
  String get attachments;

  /// No description provided for @noAttachments.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce jointe'**
  String get noAttachments;

  /// No description provided for @yourRating.
  ///
  /// In fr, this message translates to:
  /// **'Votre évaluation'**
  String get yourRating;

  /// No description provided for @rateResolution.
  ///
  /// In fr, this message translates to:
  /// **'Évaluez la résolution de votre réclamation'**
  String get rateResolution;

  /// No description provided for @submitRatingAction.
  ///
  /// In fr, this message translates to:
  /// **'Soumettre l\'évaluation'**
  String get submitRatingAction;

  /// No description provided for @thanksForRating.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre évaluation'**
  String get thanksForRating;

  /// No description provided for @editClaimAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la réclamation'**
  String get editClaimAction;

  /// No description provided for @deleteClaimAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la réclamation'**
  String get deleteClaimAction;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la réclamation ?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible. Votre réclamation sera définitivement supprimée.'**
  String get deleteConfirmMessage;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @claimDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Réclamation supprimée'**
  String get claimDeleted;

  /// No description provided for @editClaimTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la réclamation'**
  String get editClaimTitle;

  /// No description provided for @editClaimNotice.
  ///
  /// In fr, this message translates to:
  /// **'Seules les réclamations en attente peuvent être modifiées. La catégorie et la priorité seront automatiquement redéterminées par l\'IA selon le nouveau contenu.'**
  String get editClaimNotice;

  /// No description provided for @claimTitleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Titre de la réclamation'**
  String get claimTitleLabel;

  /// No description provided for @claimTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex : Virement non exécuté'**
  String get claimTitleHint;

  /// No description provided for @titleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Titre requis'**
  String get titleRequired;

  /// No description provided for @claimDescLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description détaillée'**
  String get claimDescLabel;

  /// No description provided for @claimDescHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre problème en détail...'**
  String get claimDescHint;

  /// No description provided for @descMinLength.
  ///
  /// In fr, this message translates to:
  /// **'20 caractères minimum'**
  String get descMinLength;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @newClaimTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle réclamation'**
  String get newClaimTitle;

  /// No description provided for @submitClaimAction.
  ///
  /// In fr, this message translates to:
  /// **'Soumettre la réclamation'**
  String get submitClaimAction;

  /// No description provided for @stepDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails'**
  String get stepDetails;

  /// No description provided for @stepTypePriority.
  ///
  /// In fr, this message translates to:
  /// **'Type & Priorité'**
  String get stepTypePriority;

  /// No description provided for @stepFiles.
  ///
  /// In fr, this message translates to:
  /// **'Fichiers'**
  String get stepFiles;

  /// No description provided for @aiAssistant.
  ///
  /// In fr, this message translates to:
  /// **'Assistant IA'**
  String get aiAssistant;

  /// No description provided for @aiAssistantDesc.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre problème — notre IA détectera automatiquement la catégorie et la priorité.'**
  String get aiAssistantDesc;

  /// No description provided for @aiAnalyzing.
  ///
  /// In fr, this message translates to:
  /// **'Analyse IA en cours...'**
  String get aiAnalyzing;

  /// No description provided for @aiSuggested.
  ///
  /// In fr, this message translates to:
  /// **'Détecté par l\'IA : {category} · priorité {priority}'**
  String aiSuggested(String category, String priority);

  /// No description provided for @priorityLowOption.
  ///
  /// In fr, this message translates to:
  /// **'BASSE'**
  String get priorityLowOption;

  /// No description provided for @priorityNormalOption.
  ///
  /// In fr, this message translates to:
  /// **'NORMALE'**
  String get priorityNormalOption;

  /// No description provided for @priorityHighOption.
  ///
  /// In fr, this message translates to:
  /// **'HAUTE'**
  String get priorityHighOption;

  /// No description provided for @filesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pièces jointes'**
  String get filesTitle;

  /// No description provided for @filesDesc.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des documents ou captures d\'écran pour appuyer votre réclamation.'**
  String get filesDesc;

  /// No description provided for @uploading.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours...'**
  String get uploading;

  /// No description provided for @tapToAddFile.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez pour ajouter un fichier'**
  String get tapToAddFile;

  /// No description provided for @fileTypesHint.
  ///
  /// In fr, this message translates to:
  /// **'PDF, JPG, PNG — max 10 MB'**
  String get fileTypesHint;

  /// No description provided for @claimSubmittedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réclamation soumise !'**
  String get claimSubmittedTitle;

  /// No description provided for @claimSubmittedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Référence : {reference}\nVous recevrez une notification dès qu\'elle sera traitée.'**
  String claimSubmittedMessage(String reference);

  /// No description provided for @viewMyClaim.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma réclamation'**
  String get viewMyClaim;

  /// No description provided for @assistantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Assistant STB'**
  String get assistantTitle;

  /// No description provided for @online.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get online;

  /// No description provided for @messageHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez un message...'**
  String get messageHint;

  /// No description provided for @supportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Support STB'**
  String get supportTitle;

  /// No description provided for @supportEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contactez-nous'**
  String get supportEmptyTitle;

  /// No description provided for @supportEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un conseiller STB vous répondra dès que possible. Écrivez votre premier message ci-dessous.'**
  String get supportEmptyMessage;

  /// No description provided for @suggestionStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut de ma réclamation'**
  String get suggestionStatus;

  /// No description provided for @suggestionContact.
  ///
  /// In fr, this message translates to:
  /// **'Contacter un conseiller'**
  String get suggestionContact;

  /// No description provided for @suggestionDelay.
  ///
  /// In fr, this message translates to:
  /// **'Délai de traitement'**
  String get suggestionDelay;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @unreadCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} non lue{count, plural, one{} other{s}}'**
  String unreadCount(int count);

  /// No description provided for @markAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout lire'**
  String get markAllRead;

  /// No description provided for @noNotificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get noNotificationsTitle;

  /// No description provided for @noNotificationsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes à jour !'**
  String get noNotificationsMessage;

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get thisWeek;

  /// No description provided for @older.
  ///
  /// In fr, this message translates to:
  /// **'Plus ancien'**
  String get older;

  /// No description provided for @yesterdayAt.
  ///
  /// In fr, this message translates to:
  /// **'Hier {time}'**
  String yesterdayAt(String time);

  /// No description provided for @errorLoadingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de chargement'**
  String get errorLoadingTitle;

  /// No description provided for @genericErrorShort.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get genericErrorShort;

  /// No description provided for @genericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Veuillez réessayer.'**
  String get genericError;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @categoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get categoryOther;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navClaims.
  ///
  /// In fr, this message translates to:
  /// **'Réclamations'**
  String get navClaims;

  /// No description provided for @navAssistant.
  ///
  /// In fr, this message translates to:
  /// **'Assistant'**
  String get navAssistant;

  /// No description provided for @navNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusInProgress;

  /// No description provided for @statusEscalated.
  ///
  /// In fr, this message translates to:
  /// **'Escaladée'**
  String get statusEscalated;

  /// No description provided for @statusResolved.
  ///
  /// In fr, this message translates to:
  /// **'Résolue'**
  String get statusResolved;

  /// No description provided for @statusClosed.
  ///
  /// In fr, this message translates to:
  /// **'Clôturée'**
  String get statusClosed;

  /// No description provided for @statusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Rejetée'**
  String get statusRejected;

  /// No description provided for @statusUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Inconnue'**
  String get statusUnknown;

  /// No description provided for @priorityHighLabel.
  ///
  /// In fr, this message translates to:
  /// **'Haute'**
  String get priorityHighLabel;

  /// No description provided for @priorityLowLabel.
  ///
  /// In fr, this message translates to:
  /// **'Basse'**
  String get priorityLowLabel;

  /// No description provided for @priorityNormalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get priorityNormalLabel;

  /// No description provided for @categoryTransfer.
  ///
  /// In fr, this message translates to:
  /// **'Virement'**
  String get categoryTransfer;

  /// No description provided for @categoryCard.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get categoryCard;

  /// No description provided for @categoryAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get categoryAccount;

  /// No description provided for @categoryCredit.
  ///
  /// In fr, this message translates to:
  /// **'Crédit'**
  String get categoryCredit;

  /// No description provided for @categoryFraud.
  ///
  /// In fr, this message translates to:
  /// **'Fraude'**
  String get categoryFraud;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @personalInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations personnelles'**
  String get personalInfo;

  /// No description provided for @security.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get security;

  /// No description provided for @currentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get currentPassword;

  /// No description provided for @changePasswordButton.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePasswordButton;

  /// No description provided for @notificationPrefs.
  ///
  /// In fr, this message translates to:
  /// **'Préférences de notification'**
  String get notificationPrefs;

  /// No description provided for @pushNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications push'**
  String get pushNotifications;

  /// No description provided for @emailNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications par email'**
  String get emailNotifications;

  /// No description provided for @smsNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications par SMS'**
  String get smsNotifications;

  /// No description provided for @languageSection.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageSection;

  /// No description provided for @languageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez vous reconnecter pour accéder à votre compte.'**
  String get logoutConfirmMessage;

  /// No description provided for @profileUpdatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour'**
  String get profileUpdatedMessage;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe modifié'**
  String get passwordChangedMessage;

  /// No description provided for @preferencesSavedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Préférences enregistrées'**
  String get preferencesSavedMessage;

  /// No description provided for @languageUpdatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Langue mise à jour'**
  String get languageUpdatedMessage;

  /// No description provided for @connexionBiometrique.
  ///
  /// In fr, this message translates to:
  /// **'Connexion biométrique'**
  String get connexionBiometrique;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
