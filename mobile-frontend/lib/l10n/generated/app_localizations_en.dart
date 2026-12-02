// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'STB ReclamApp';

  @override
  String get bankName => 'Société Tunisienne de Banque';

  @override
  String get systemSubtitle => 'Customer Complaints System';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginWelcome => 'Welcome to your STB space';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get emailRequired => 'Email required';

  @override
  String get emailInvalid => 'Invalid email';

  @override
  String get passwordMinLength => 'At least 8 characters';

  @override
  String get login => 'Sign in';

  @override
  String get biometricLogin => 'Biometric login';

  @override
  String get notRegistered => 'Not registered yet? ';

  @override
  String get register => 'Sign up';

  @override
  String stepOf(int step) {
    return 'Step $step/3';
  }

  @override
  String get cinLengthError => 'CIN must contain 8 digits';

  @override
  String get numCompteRequired => 'Account number required';

  @override
  String get fullNameRequired => 'Full name required (min 3 characters)';

  @override
  String get phoneInvalid => 'Invalid phone number (e.g. +21612345678)';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get personalInfoTitle => 'Personal Information';

  @override
  String get personalInfoSubtitle => 'Enter your banking details';

  @override
  String get cin => 'CIN';

  @override
  String get numCompteLabel => 'Bank account number';

  @override
  String get fullName => 'Full name';

  @override
  String get contactInfoTitle => 'Contact Information';

  @override
  String get contactInfoSubtitle => 'How to reach you';

  @override
  String get emailAddress => 'Email address';

  @override
  String get phoneLabel => 'Phone (+216 12345678)';

  @override
  String get securityTitle => 'Account Security';

  @override
  String get securitySubtitle => 'Choose a strong password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordHint =>
      'Minimum 8 characters, including uppercase and digits';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get createAccount => 'Create account';

  @override
  String get verificationTitle => 'Verification';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String get codeSentTo => 'Code sent to';

  @override
  String get enter6Digits => 'Please enter the 6-digit code';

  @override
  String get verifyCode => 'Verify code';

  @override
  String get codeNotReceived => 'Didn\'t receive the code?';

  @override
  String get resend => 'Resend';

  @override
  String resendCountdown(int seconds) {
    return 'Resend (${seconds}s)';
  }

  @override
  String get otpExpiryInfo =>
      'The code expires after 5 minutes. Check your spam folder.';

  @override
  String get accountVerifiedSuccess => 'Account verified! You can now sign in';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get resetPasswordHeading => 'Reset password';

  @override
  String get resetPasswordDesc =>
      'Enter your STB email. We\'ll send you a code to reset your password.';

  @override
  String get sendCode => 'Send code';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String codeSentToEmail(String email) {
    return 'Code sent to $email';
  }

  @override
  String get codeReceivedLabel => 'Code received by email';

  @override
  String get code6DigitsRequired => '6-digit code required';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get passwordComplexity =>
      'Uppercase letter, digit and special character required';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get resetButton => 'Reset';

  @override
  String get greetingMorning => 'Good morning 🌅';

  @override
  String get greetingAfternoon => 'Good afternoon ☀️';

  @override
  String get greetingEvening => 'Good evening 🌙';

  @override
  String get defaultUser => 'User';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get seeAll => 'See all';

  @override
  String get recentClaims => 'Recent claims';

  @override
  String get newClaimAction => 'New\nclaim';

  @override
  String get myClaimsAction => 'My\nclaims';

  @override
  String get virtualAssistantAction => 'Virtual\nassistant';

  @override
  String get settingsAction => 'Settings';

  @override
  String get pendingStat => 'Pending';

  @override
  String get inProgressStat => 'In progress';

  @override
  String get resolvedStat => 'Resolved';

  @override
  String get noClaimsTitle => 'No claims';

  @override
  String get noClaimsMessage => 'Start by creating your first claim';

  @override
  String get newClaimFab => 'New claim';

  @override
  String get noTitle => 'Untitled';

  @override
  String get myClaimsTitle => 'My Claims';

  @override
  String get filterAll => 'All';

  @override
  String get searchHint => 'Search by title or reference...';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsMessage => 'Try changing your search criteria';

  @override
  String get createClaimAction => 'Create a claim';

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String daysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get reference => 'Reference';

  @override
  String get submissionDate => 'Submission date';

  @override
  String get category => 'Category';

  @override
  String get priority => 'Priority';

  @override
  String get priorityAutoDetected =>
      'Category and priority are automatically determined by our AI based on your claim\'s content and cannot be changed manually.';

  @override
  String get slaTracking => 'Processing time (SLA)';

  @override
  String get processingTime => 'Processing time';

  @override
  String get completed => 'Completed';

  @override
  String get deadlinePassed => 'Deadline passed';

  @override
  String daysRemaining(int count) {
    return '${count}d left';
  }

  @override
  String hoursRemaining(int count) {
    return '${count}h left';
  }

  @override
  String get workflow => 'Workflow';

  @override
  String get attachments => 'Attachments';

  @override
  String get noAttachments => 'No attachments';

  @override
  String get yourRating => 'Your rating';

  @override
  String get rateResolution => 'Rate the resolution of your claim';

  @override
  String get submitRatingAction => 'Submit rating';

  @override
  String get thanksForRating => 'Thank you for your rating';

  @override
  String get editClaimAction => 'Edit claim';

  @override
  String get deleteClaimAction => 'Delete claim';

  @override
  String get deleteConfirmTitle => 'Delete this claim?';

  @override
  String get deleteConfirmMessage =>
      'This action cannot be undone. Your claim will be permanently deleted.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get claimDeleted => 'Claim deleted';

  @override
  String get editClaimTitle => 'Edit claim';

  @override
  String get editClaimNotice =>
      'Only pending claims can be edited. Category and priority will be automatically re-determined by AI based on the new content.';

  @override
  String get claimTitleLabel => 'Claim title';

  @override
  String get claimTitleHint => 'e.g. Transfer not executed';

  @override
  String get titleRequired => 'Title required';

  @override
  String get claimDescLabel => 'Detailed description';

  @override
  String get claimDescHint => 'Describe your problem in detail...';

  @override
  String get descMinLength => '20 characters minimum';

  @override
  String get save => 'Save';

  @override
  String get newClaimTitle => 'New claim';

  @override
  String get submitClaimAction => 'Submit claim';

  @override
  String get stepDetails => 'Details';

  @override
  String get stepTypePriority => 'Type & Priority';

  @override
  String get stepFiles => 'Files';

  @override
  String get aiAssistant => 'AI Assistant';

  @override
  String get aiAssistantDesc =>
      'Describe your problem — our AI will automatically detect the category and priority.';

  @override
  String get aiAnalyzing => 'AI analysis in progress...';

  @override
  String aiSuggested(String category, String priority) {
    return 'AI detected: $category · priority $priority';
  }

  @override
  String get priorityLowOption => 'LOW';

  @override
  String get priorityNormalOption => 'NORMAL';

  @override
  String get priorityHighOption => 'HIGH';

  @override
  String get filesTitle => 'Attachments';

  @override
  String get filesDesc => 'Add documents or screenshots to support your claim.';

  @override
  String get uploading => 'Uploading...';

  @override
  String get tapToAddFile => 'Tap to add a file';

  @override
  String get fileTypesHint => 'PDF, JPG, PNG — max 10 MB';

  @override
  String get claimSubmittedTitle => 'Claim submitted!';

  @override
  String claimSubmittedMessage(String reference) {
    return 'Reference: $reference\nYou\'ll be notified as soon as it\'s processed.';
  }

  @override
  String get viewMyClaim => 'View my claim';

  @override
  String get assistantTitle => 'STB Assistant';

  @override
  String get online => 'Online';

  @override
  String get messageHint => 'Write a message...';

  @override
  String get supportTitle => 'STB Support';

  @override
  String get supportEmptyTitle => 'Contact us';

  @override
  String get supportEmptyMessage =>
      'An STB advisor will get back to you as soon as possible. Write your first message below.';

  @override
  String get suggestionStatus => 'Status of my claim';

  @override
  String get suggestionContact => 'Contact an advisor';

  @override
  String get suggestionDelay => 'Processing time';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String unreadCount(int count) {
    return '$count unread';
  }

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotificationsTitle => 'No notifications';

  @override
  String get noNotificationsMessage => 'You\'re all caught up!';

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This week';

  @override
  String get older => 'Older';

  @override
  String yesterdayAt(String time) {
    return 'Yesterday $time';
  }

  @override
  String get errorLoadingTitle => 'Loading error';

  @override
  String get genericErrorShort => 'An error occurred';

  @override
  String get genericError => 'An error occurred. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get categoryOther => 'Other';

  @override
  String get navHome => 'Home';

  @override
  String get navClaims => 'Claims';

  @override
  String get navAssistant => 'Assistant';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusEscalated => 'Escalated';

  @override
  String get statusResolved => 'Resolved';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get priorityHighLabel => 'High';

  @override
  String get priorityLowLabel => 'Low';

  @override
  String get priorityNormalLabel => 'Normal';

  @override
  String get categoryTransfer => 'Transfer';

  @override
  String get categoryCard => 'Card';

  @override
  String get categoryAccount => 'Account';

  @override
  String get categoryCredit => 'Credit';

  @override
  String get categoryFraud => 'Fraud';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get personalInfo => 'Personal information';

  @override
  String get security => 'Security';

  @override
  String get currentPassword => 'Current password';

  @override
  String get changePasswordButton => 'Change password';

  @override
  String get notificationPrefs => 'Notification preferences';

  @override
  String get pushNotifications => 'Push notifications';

  @override
  String get emailNotifications => 'Email notifications';

  @override
  String get smsNotifications => 'SMS notifications';

  @override
  String get languageSection => 'Language';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirmTitle => 'Sign out?';

  @override
  String get logoutConfirmMessage =>
      'You\'ll need to sign in again to access your account.';

  @override
  String get profileUpdatedMessage => 'Profile updated';

  @override
  String get passwordChangedMessage => 'Password changed';

  @override
  String get preferencesSavedMessage => 'Preferences saved';

  @override
  String get languageUpdatedMessage => 'Language updated';

  @override
  String get connexionBiometrique => 'Biometric login';
}
