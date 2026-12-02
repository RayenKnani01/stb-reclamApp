// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'STB ReclamApp';

  @override
  String get bankName => 'Société Tunisienne de Banque';

  @override
  String get systemSubtitle => 'Système de Réclamations Clients';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginWelcome => 'Bienvenue sur votre espace STB';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get emailRequired => 'Email requis';

  @override
  String get emailInvalid => 'Email invalide';

  @override
  String get passwordMinLength => '8 caractères minimum';

  @override
  String get login => 'Se connecter';

  @override
  String get biometricLogin => 'Connexion biométrique';

  @override
  String get notRegistered => 'Pas encore inscrit ? ';

  @override
  String get register => 'S\'inscrire';

  @override
  String stepOf(int step) {
    return 'Étape $step/3';
  }

  @override
  String get cinLengthError => 'CIN doit contenir 8 chiffres';

  @override
  String get numCompteRequired => 'Numéro de compte requis';

  @override
  String get fullNameRequired => 'Nom complet requis (min 3 caractères)';

  @override
  String get phoneInvalid => 'Numéro de téléphone invalide (ex: +21612345678)';

  @override
  String get passwordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get personalInfoTitle => 'Informations Personnelles';

  @override
  String get personalInfoSubtitle => 'Entrez vos informations bancaires';

  @override
  String get cin => 'CIN';

  @override
  String get numCompteLabel => 'Numéro de compte bancaire';

  @override
  String get fullName => 'Nom complet';

  @override
  String get contactInfoTitle => 'Informations de Contact';

  @override
  String get contactInfoSubtitle => 'Comment vous joindre';

  @override
  String get emailAddress => 'Adresse email';

  @override
  String get phoneLabel => 'Téléphone (+216 12345678)';

  @override
  String get securityTitle => 'Sécurité du Compte';

  @override
  String get securitySubtitle => 'Choisissez un mot de passe fort';

  @override
  String get confirmPassword => 'Confirmer mot de passe';

  @override
  String get passwordHint =>
      'Minimum 8 caractères, incluant majuscules et chiffres';

  @override
  String get previous => 'Précédent';

  @override
  String get next => 'Suivant';

  @override
  String get createAccount => 'Créer le compte';

  @override
  String get verificationTitle => 'Vérification';

  @override
  String get checkEmailTitle => 'Vérifiez votre email';

  @override
  String get codeSentTo => 'Code envoyé à';

  @override
  String get enter6Digits => 'Veuillez entrer les 6 chiffres du code';

  @override
  String get verifyCode => 'Vérifier le code';

  @override
  String get codeNotReceived => 'Code non reçu?';

  @override
  String get resend => 'Renvoyer';

  @override
  String resendCountdown(int seconds) {
    return 'Renvoyer (${seconds}s)';
  }

  @override
  String get otpExpiryInfo =>
      'Le code expire après 5 minutes. Vérifiez vos spams.';

  @override
  String get accountVerifiedSuccess =>
      'Compte vérifié! Vous pouvez maintenant vous connecter';

  @override
  String get forgotPasswordTitle => 'Mot de passe oublié';

  @override
  String get resetPasswordHeading => 'Réinitialiser le mot de passe';

  @override
  String get resetPasswordDesc =>
      'Entrez votre email STB. Nous vous enverrons un code pour réinitialiser votre mot de passe.';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get newPasswordTitle => 'Nouveau mot de passe';

  @override
  String codeSentToEmail(String email) {
    return 'Code envoyé à $email';
  }

  @override
  String get codeReceivedLabel => 'Code reçu par email';

  @override
  String get code6DigitsRequired => 'Code à 6 chiffres requis';

  @override
  String get newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get passwordComplexity =>
      'Majuscule, chiffre et caractère spécial requis';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get resetButton => 'Réinitialiser';

  @override
  String get greetingMorning => 'Bonjour 🌅';

  @override
  String get greetingAfternoon => 'Bon après-midi ☀️';

  @override
  String get greetingEvening => 'Bonsoir 🌙';

  @override
  String get defaultUser => 'Utilisateur';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get recentClaims => 'Réclamations récentes';

  @override
  String get newClaimAction => 'Nouvelle\nréclamation';

  @override
  String get myClaimsAction => 'Mes\nréclamations';

  @override
  String get virtualAssistantAction => 'Assistant\nvirtuel';

  @override
  String get settingsAction => 'Paramètres';

  @override
  String get pendingStat => 'En attente';

  @override
  String get inProgressStat => 'En cours';

  @override
  String get resolvedStat => 'Résolues';

  @override
  String get noClaimsTitle => 'Aucune réclamation';

  @override
  String get noClaimsMessage =>
      'Commencez par créer votre première réclamation';

  @override
  String get newClaimFab => 'Nouvelle réclamation';

  @override
  String get noTitle => 'Sans titre';

  @override
  String get myClaimsTitle => 'Mes Réclamations';

  @override
  String get filterAll => 'Tous';

  @override
  String get searchHint => 'Rechercher par titre ou référence...';

  @override
  String get noResultsTitle => 'Aucun résultat';

  @override
  String get noResultsMessage =>
      'Essayez de modifier vos critères de recherche';

  @override
  String get createClaimAction => 'Créer une réclamation';

  @override
  String minutesAgo(int count) {
    return 'Il y a ${count}m';
  }

  @override
  String hoursAgo(int count) {
    return 'Il y a ${count}h';
  }

  @override
  String daysAgo(int count) {
    return 'Il y a ${count}j';
  }

  @override
  String get reference => 'Référence';

  @override
  String get submissionDate => 'Date de soumission';

  @override
  String get category => 'Catégorie';

  @override
  String get priority => 'Priorité';

  @override
  String get priorityAutoDetected =>
      'La catégorie et la priorité sont déterminées automatiquement par notre IA selon le contenu de votre réclamation et ne peuvent pas être modifiées manuellement.';

  @override
  String get slaTracking => 'Suivi du délai (SLA)';

  @override
  String get processingTime => 'Délai de traitement';

  @override
  String get completed => 'Terminé';

  @override
  String get deadlinePassed => 'Délai dépassé';

  @override
  String daysRemaining(int count) {
    return '$count j restant';
  }

  @override
  String hoursRemaining(int count) {
    return '$count h restant';
  }

  @override
  String get workflow => 'Workflow';

  @override
  String get attachments => 'Pièces jointes';

  @override
  String get noAttachments => 'Aucune pièce jointe';

  @override
  String get yourRating => 'Votre évaluation';

  @override
  String get rateResolution => 'Évaluez la résolution de votre réclamation';

  @override
  String get submitRatingAction => 'Soumettre l\'évaluation';

  @override
  String get thanksForRating => 'Merci pour votre évaluation';

  @override
  String get editClaimAction => 'Modifier la réclamation';

  @override
  String get deleteClaimAction => 'Supprimer la réclamation';

  @override
  String get deleteConfirmTitle => 'Supprimer la réclamation ?';

  @override
  String get deleteConfirmMessage =>
      'Cette action est irréversible. Votre réclamation sera définitivement supprimée.';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get claimDeleted => 'Réclamation supprimée';

  @override
  String get editClaimTitle => 'Modifier la réclamation';

  @override
  String get editClaimNotice =>
      'Seules les réclamations en attente peuvent être modifiées. La catégorie et la priorité seront automatiquement redéterminées par l\'IA selon le nouveau contenu.';

  @override
  String get claimTitleLabel => 'Titre de la réclamation';

  @override
  String get claimTitleHint => 'Ex : Virement non exécuté';

  @override
  String get titleRequired => 'Titre requis';

  @override
  String get claimDescLabel => 'Description détaillée';

  @override
  String get claimDescHint => 'Décrivez votre problème en détail...';

  @override
  String get descMinLength => '20 caractères minimum';

  @override
  String get save => 'Enregistrer';

  @override
  String get newClaimTitle => 'Nouvelle réclamation';

  @override
  String get submitClaimAction => 'Soumettre la réclamation';

  @override
  String get stepDetails => 'Détails';

  @override
  String get stepTypePriority => 'Type & Priorité';

  @override
  String get stepFiles => 'Fichiers';

  @override
  String get aiAssistant => 'Assistant IA';

  @override
  String get aiAssistantDesc =>
      'Décrivez votre problème — notre IA détectera automatiquement la catégorie et la priorité.';

  @override
  String get aiAnalyzing => 'Analyse IA en cours...';

  @override
  String aiSuggested(String category, String priority) {
    return 'Détecté par l\'IA : $category · priorité $priority';
  }

  @override
  String get priorityLowOption => 'BASSE';

  @override
  String get priorityNormalOption => 'NORMALE';

  @override
  String get priorityHighOption => 'HAUTE';

  @override
  String get filesTitle => 'Pièces jointes';

  @override
  String get filesDesc =>
      'Ajoutez des documents ou captures d\'écran pour appuyer votre réclamation.';

  @override
  String get uploading => 'Envoi en cours...';

  @override
  String get tapToAddFile => 'Appuyez pour ajouter un fichier';

  @override
  String get fileTypesHint => 'PDF, JPG, PNG — max 10 MB';

  @override
  String get claimSubmittedTitle => 'Réclamation soumise !';

  @override
  String claimSubmittedMessage(String reference) {
    return 'Référence : $reference\nVous recevrez une notification dès qu\'elle sera traitée.';
  }

  @override
  String get viewMyClaim => 'Voir ma réclamation';

  @override
  String get assistantTitle => 'Assistant STB';

  @override
  String get online => 'En ligne';

  @override
  String get messageHint => 'Écrivez un message...';

  @override
  String get supportTitle => 'Support STB';

  @override
  String get supportEmptyTitle => 'Contactez-nous';

  @override
  String get supportEmptyMessage =>
      'Un conseiller STB vous répondra dès que possible. Écrivez votre premier message ci-dessous.';

  @override
  String get suggestionStatus => 'Statut de ma réclamation';

  @override
  String get suggestionContact => 'Contacter un conseiller';

  @override
  String get suggestionDelay => 'Délai de traitement';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    return '$count non lue$_temp0';
  }

  @override
  String get markAllRead => 'Tout lire';

  @override
  String get noNotificationsTitle => 'Aucune notification';

  @override
  String get noNotificationsMessage => 'Vous êtes à jour !';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get older => 'Plus ancien';

  @override
  String yesterdayAt(String time) {
    return 'Hier $time';
  }

  @override
  String get errorLoadingTitle => 'Erreur de chargement';

  @override
  String get genericErrorShort => 'Une erreur est survenue';

  @override
  String get genericError => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get retry => 'Réessayer';

  @override
  String get categoryOther => 'Autre';

  @override
  String get navHome => 'Accueil';

  @override
  String get navClaims => 'Réclamations';

  @override
  String get navAssistant => 'Assistant';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profil';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusEscalated => 'Escaladée';

  @override
  String get statusResolved => 'Résolue';

  @override
  String get statusClosed => 'Clôturée';

  @override
  String get statusRejected => 'Rejetée';

  @override
  String get statusUnknown => 'Inconnue';

  @override
  String get priorityHighLabel => 'Haute';

  @override
  String get priorityLowLabel => 'Basse';

  @override
  String get priorityNormalLabel => 'Normale';

  @override
  String get categoryTransfer => 'Virement';

  @override
  String get categoryCard => 'Carte';

  @override
  String get categoryAccount => 'Compte';

  @override
  String get categoryCredit => 'Crédit';

  @override
  String get categoryFraud => 'Fraude';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get personalInfo => 'Informations personnelles';

  @override
  String get security => 'Sécurité';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get changePasswordButton => 'Changer le mot de passe';

  @override
  String get notificationPrefs => 'Préférences de notification';

  @override
  String get pushNotifications => 'Notifications push';

  @override
  String get emailNotifications => 'Notifications par email';

  @override
  String get smsNotifications => 'Notifications par SMS';

  @override
  String get languageSection => 'Langue';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmMessage =>
      'Vous devrez vous reconnecter pour accéder à votre compte.';

  @override
  String get profileUpdatedMessage => 'Profil mis à jour';

  @override
  String get passwordChangedMessage => 'Mot de passe modifié';

  @override
  String get preferencesSavedMessage => 'Préférences enregistrées';

  @override
  String get languageUpdatedMessage => 'Langue mise à jour';

  @override
  String get connexionBiometrique => 'Connexion biométrique';
}
