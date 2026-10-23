// ─── AppLocale ────────────────────────────────────────────────────────────────
// Central localization file.
// All translation keys are defined as static const Strings.
// Three Maps hold the translations: EN (English), HI (Hindi), MR (Marathi).
//
// Usage in widgets:
//   context.formatString(AppLocale.welcome, [])
// ─────────────────────────────────────────────────────────────────────────────

mixin AppLocale {
  // ─── Login Screen ────────────────────────────────────────────────────────
  static const String enterYourNumber = 'enter_your_number';
  static const String getStarted = 'get_started';
  static const String verifyNumbersMsg = 'verify_numbers_msg';
  static const String enterMobile = 'enter_mobile';
  static const String sendVerificationCode = 'send_verification_code';
  static const String getOtp = 'get_otp';

  // ─── OTP Screen ──────────────────────────────────────────────────────────
  static const String verifyYour = 'verify_your';
  static const String numberLabel = 'number_label';
  static const String enterCodeSentTo = 'enter_code_sent_to';
  static const String didntReceiveCode = 'didnt_receive_code';
  static const String resendCode = 'resend_code';
  static const String resendOtpIn = 'resend_otp_in';
  static const String secLabel = 'sec_label';
  static const String verifyOtp = 'verify_otp';
  static const String loginSuccessful = 'login_successful';
  static const String loggedInSuccessfully = 'logged_in_successfully';
  static const String otpSentTo = 'otp_sent_to';

  // ─── Profile Setup Screen ─────────────────────────────────────────────────
  static const String partnerOnboarding = 'partner_onboarding';
  static const String profileSetupTitle = 'profile_setup_title';
  static const String stepOf = 'step_of';
  static const String personalInfo = 'personal_info';
  static const String addressDetails = 'address_details';
  static const String serviceLocation = 'service_location';
  static const String addDocuments = 'add_documents';
  static const String createBankDetails = 'create_bank_details';
  static const String uploadPhoto = 'upload_photo';
  static const String selectUploadOption = 'select_upload_option';
  static const String camera = 'camera';
  static const String gallery = 'gallery';
  static const String firstNameLabel = 'first_name_label';
  static const String enterFirstName = 'enter_first_name';
  static const String mobileNumberLabel = 'mobile_number_label';
  static const String enterMobileNumber = 'enter_mobile_number';
  static const String emailIdLabel = 'email_id_label';
  static const String emailAddressHint = 'email_address_hint';
  static const String selectYourCategory = 'select_your_category';
  static const String selectHint = 'select_hint';
  static const String stateLabel = 'state_label';
  static const String cityLabel = 'city_label';
  static const String fullAddressLabel = 'full_address_label';
  static const String pinCodeLabel = 'pin_code_label';
  static const String fullNameLabel = 'full_name_label';
  static const String selectServiceLocations = 'select_service_locations';
  static const String aadharNumberLabel = 'aadhar_number_label';
  static const String panNumberLabel = 'pan_number_label';
  static const String aadharFrontLabel = 'aadhar_front_label';
  static const String aadharBackLabel = 'aadhar_back_label';
  static const String panCardLabel = 'pan_card_label';
  static const String beneficiaryNameLabel = 'beneficiary_name_label';
  static const String accountNumberLabel = 'account_number_label';
  static const String ifscCodeLabel = 'ifsc_code_label';
  static const String bankNameLabel = 'bank_name_label';
  static const String branchLabel = 'branch_label';
  static const String passbookLabel = 'passbook_label';
  static const String submitProfile = 'submit_profile';
  static const String nextLabel = 'next_label';
  static const String stepSavedSuccess = 'step_saved_success';
  static const String stepFailed = 'step_failed';
  static const String step1Saved = 'step1_saved';
  static const String step2Saved = 'step2_saved';
  static const String step3Saved = 'step3_saved';
  static const String step4Saved = 'step4_saved';
  static const String enterAddress = 'enter_address';
  static const String enterPinCode = 'enter_pin_code';
  static const String enterFullName = 'enter_full_name';
  static const String enterAadhar = 'enter_aadhar';
  static const String enterPan = 'enter_pan';
  static const String enterBeneficiary = 'enter_beneficiary';
  static const String enterAccount = 'enter_account';
  static const String confirmAccount = 'confirm_account';
  static const String enterIfsc = 'enter_ifsc';
  static const String enterBankName = 'enter_bank_name';
  static const String enterBranch = 'enter_branch';
  static const String uploadFront = 'upload_front';
  static const String uploadBack = 'upload_back';
  static const String uploadPan = 'upload_pan';
  static const String uploadPassbook = 'upload_passbook';
  static const String tapToUpload = 'tap_to_upload';
  static const String exitRegistrationTitle = 'exit_registration_title';
  static const String exitRegistrationDesc = 'exit_registration_desc';
  static const String exitApp = 'exit_app';
  static const String stayLabel = 'stay_label';

  // ─── Home Screen ──────────────────────────────────────────────────────────
  static const String welcome = 'welcome';
  static const String totalLeads = 'total_leads';
  static const String thisWeek = 'this_week';
  static const String conversion = 'conversion';
  static const String online = 'online';
  static const String offline = 'offline';
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String completed = 'completed';
  static const String noLeadsFound = 'no_leads_found';
  static const String noLeadsDesc = 'no_leads_desc';
  static const String callLabel = 'call_label';
  static const String whatsapp = 'whatsapp';
  static const String acceptLead = 'accept_lead';
  static const String hot = 'hot';
  static const String warm = 'warm';
  static const String residential = 'residential';
  static const String errorTryAgain = 'error_try_again';

  // ─── Profile Screen ───────────────────────────────────────────────────────
  static const String profileTitle = 'profile_title';
  static const String general = 'general';
  static const String profileSetting = 'profile_setting';
  static const String subscription = 'subscription';
  static const String language = 'language';
  static const String manageWithdrawals = 'manage_withdrawals';
  static const String logoutLabel = 'logout_label';
  static const String logoutConfirm = 'logout_confirm';
  static const String cancelLabel = 'cancel_label';
  static const String termsAndConditions = 'terms_and_conditions';
  static const String privacyPolicy = 'privacy_policy';
  static const String termsSubtitle = 'terms_subtitle';
  static const String privacySubtitle = 'privacy_subtitle';
  static const String lastUpdated = 'last_updated';
  static const String profileIncompleteTitle = 'profile_incomplete_title';
  static const String profileIncompleteDesc = 'profile_incomplete_desc';
  static const String completeProfile = 'complete_profile';

  // Terms & Conditions Sections
  static const String termsSec1Title = 'terms_sec1_title';
  static const String termsSec1Desc = 'terms_sec1_desc';
  static const String termsSec2Title = 'terms_sec2_title';
  static const String termsSec2Desc = 'terms_sec2_desc';
  static const String termsSec3Title = 'terms_sec3_title';
  static const String termsSec3Desc = 'terms_sec3_desc';
  static const String termsSec4Title = 'terms_sec4_title';
  static const String termsSec4Desc = 'terms_sec4_desc';
  static const String termsSec5Title = 'terms_sec5_title';
  static const String termsSec5Desc = 'terms_sec5_desc';
  static const String termsSec6Title = 'terms_sec6_title';
  static const String termsSec6Desc = 'terms_sec6_desc';

  // Privacy Policy Sections
  static const String privacySec1Title = 'privacy_sec1_title';
  static const String privacySec1Desc = 'privacy_sec1_desc';
  static const String privacySec2Title = 'privacy_sec2_title';
  static const String privacySec2Desc = 'privacy_sec2_desc';
  static const String privacySec3Title = 'privacy_sec3_title';
  static const String privacySec3Desc = 'privacy_sec3_desc';
  static const String privacySec4Title = 'privacy_sec4_title';
  static const String privacySec4Desc = 'privacy_sec4_desc';
  static const String privacySec5Title = 'privacy_sec5_title';
  static const String privacySec5Desc = 'privacy_sec5_desc';
  static const String privacySec6Title = 'privacy_sec6_title';
  static const String privacySec6Desc = 'privacy_sec6_desc';

  // ─── Subscription Screen ──────────────────────────────────────────────────
  static const String subscriptionTitle = 'subscription_title';
  static const String joinLabel = 'join_label';
  static const String premiumLabel = 'premium_label';
  static const String nowLabel = 'now_label';
  static const String subscriptionDesc = 'subscription_desc';
  static const String confirmingPayment = 'confirming_payment';
  static const String payNow = 'pay_now';
  static const String paymentConfirmed = 'payment_confirmed';
  static const String noPackagesAvailable = 'no_packages_available';
  static const String noPackageAvailable = 'no_package_available';
  static const String pleaseSelectPackage = 'please_select_package';
  static const String failedInitPayment = 'failed_init_payment';

  // ─── Language Screen ──────────────────────────────────────────────────────
  static const String selectLanguage = 'select_language';
  static const String chooseLanguage = 'choose_language';
  static const String continueLabel = 'continue_label';

  // ─── Common ───────────────────────────────────────────────────────────────
  static const String somethingWentWrong = 'something_went_wrong';

  // ══════════════════════════════════════════════════════════════════════════
  // ENGLISH
  // ══════════════════════════════════════════════════════════════════════════
  static const Map<String, dynamic> EN = {
    // Login
    enterYourNumber: 'Enter your number to',
    getStarted: 'Get started.',
    verifyNumbersMsg:
        'We verify numbers to protect our community and ensure real connections.',
    enterMobile: 'Please enter mobile number',
    sendVerificationCode: "We'll send you a verification code.",
    getOtp: 'Get OTP',

    // OTP
    verifyYour: 'Verify Your ',
    numberLabel: 'Number.',
    enterCodeSentTo: 'Enter the 4-digit code sent to',
    didntReceiveCode: "Didn't receive the code?  ",
    resendCode: 'Resend Code',
    resendOtpIn: 'Resend OTP in',
    secLabel: 'sec',
    verifyOtp: 'Verify OTP',
    loginSuccessful: 'Login Successful',
    loggedInSuccessfully: "You've been successfully logged in.",
    otpSentTo: 'OTP sent to your number',
    somethingWentWrong: 'Something went wrong. Please try again.',

    // Profile Setup
    partnerOnboarding: 'Partner Onboarding',
    profileSetupTitle: 'Profile Setup',
    stepOf: 'Step',
    personalInfo: 'Personal Info',
    addressDetails: 'Address Details',
    serviceLocation: 'Service Location',
    addDocuments: 'Add Documents',
    createBankDetails: 'Create Bank Details',
    uploadPhoto: 'Upload Photo',
    selectUploadOption: 'Select Upload Option.',
    camera: 'Camera',
    gallery: 'Gallery',
    firstNameLabel: 'First Name',
    enterFirstName: 'Enter first name',
    mobileNumberLabel: 'Mobile Number',
    enterMobileNumber: 'Enter mobile number',
    emailIdLabel: 'Email ID',
    emailAddressHint: 'Email Address',
    selectYourCategory: 'Select Your Category',
    selectHint: 'Select',
    stateLabel: 'State',
    cityLabel: 'City',
    fullAddressLabel: 'Full Address',
    pinCodeLabel: 'Pin Code',
    fullNameLabel: 'Full Name',
    selectServiceLocations: 'Select Service Locations',
    aadharNumberLabel: 'Aadhar Number',
    panNumberLabel: 'PAN Number',
    aadharFrontLabel: 'Aadhar Front',
    aadharBackLabel: 'Aadhar Back',
    panCardLabel: 'PAN Card',
    beneficiaryNameLabel: 'Beneficiary Name',
    accountNumberLabel: 'Account Number',
    ifscCodeLabel: 'IFSC Code',
    bankNameLabel: 'Bank Name',
    branchLabel: 'Branch',
    passbookLabel: 'Passbook',
    submitProfile: 'Submit Profile',
    nextLabel: 'Next',
    step1Saved: 'Step 1 info saved successfully!',
    step2Saved: 'Step 2 info saved successfully!',
    step3Saved: 'Step 3 info saved successfully!',
    step4Saved: 'Step 4 documents saved successfully!',
    stepFailed: 'Failed',
    enterAddress: 'Enter full address',
    enterPinCode: 'Enter pin code',
    enterFullName: 'Enter full name',
    enterAadhar: 'Enter Aadhar number',
    enterPan: 'Enter PAN number',
    enterBeneficiary: 'Enter beneficiary name',
    enterAccount: 'Enter account number',
    confirmAccount: 'Confirm account number',
    enterIfsc: 'Enter IFSC code',
    enterBankName: 'Enter bank name',
    enterBranch: 'Enter branch name',
    uploadFront: 'Upload Aadhar Front',
    uploadBack: 'Upload Aadhar Back',
    uploadPan: 'Upload PAN Card',
    uploadPassbook: 'Upload Passbook',
    tapToUpload: 'Tap to upload',
    exitRegistrationTitle: 'Exit Registration?',
    exitRegistrationDesc:
        'Are you sure you want to exit? Your progress is saved and you can continue anytime.',
    exitApp: 'Exit App',
    stayLabel: 'Stay',

    // Home
    welcome: 'WELCOME',
    totalLeads: 'TOTAL LEADS',
    thisWeek: 'THIS WEEK',
    conversion: 'CONVERSION',
    online: 'Online',
    offline: 'Offline',
    pending: 'Pending',
    accepted: 'Accepted',
    completed: 'Completed',
    noLeadsFound: 'No leads found',
    noLeadsDesc: 'There are currently no leads in this section.',
    callLabel: 'Call',
    whatsapp: 'WhatsApp',
    acceptLead: 'Accept Lead',
    hot: 'Hot',
    warm: 'Warm',
    residential: 'Residential',
    errorTryAgain: 'Something went wrong. Please try again.',

    // Profile
    profileTitle: 'Profile',
    general: 'General',
    profileSetting: 'Profile Setting',
    subscription: 'Subscription',
    language: 'Language',
    manageWithdrawals: 'Manage Withdrawals',
    logoutLabel: 'Logout',
    logoutConfirm: 'Are you sure you want to log out of your account?',
    cancelLabel: 'Cancel',
    termsAndConditions: 'Terms & Conditions',
    privacyPolicy: 'Privacy Policy',
    termsSubtitle: 'Read our partner terms and usage agreements',
    privacySubtitle: 'Learn how your personal data and privacy are protected',
    lastUpdated: 'Last updated: August 2026',
    profileIncompleteTitle: 'Profile Incomplete',
    profileIncompleteDesc:
        'Please complete your profile setup before subscribing to a package.',
    completeProfile: 'Complete Profile',

    // Terms & Conditions EN
    termsSec1Title: '1. Acceptance of Terms',
    termsSec1Desc:
        'By registering as a service partner on the OKJI Partner platform, you agree to comply with and be bound by these Terms and Conditions. If you disagree with any part, you may not access our services.',
    termsSec2Title: '2. Partner Eligibility & Onboarding',
    termsSec2Desc:
        'Partners must provide genuine personal identity, address verification, and trade qualifications. Providing falsified or expired identity documents (Aadhaar, PAN, Bank Details) will lead to immediate termination.',
    termsSec3Title: '3. Service Delivery & Professionalism',
    termsSec3Desc:
        'Partners are expected to maintain professional conduct, punctuality, and quality when fulfilling accepted service leads. Direct cash bypassing or demanding unauthorized additional fees is strictly prohibited.',
    termsSec4Title: '4. Lead Acceptance & Cancellation Policy',
    termsSec4Desc:
        'Repeated cancellations after accepting customer leads may result in temporary account suspension or a decrease in lead allocation priority.',
    termsSec5Title: '5. Payouts & Platform Fees',
    termsSec5Desc:
        'Payouts for completed services are disbursed to the verified partner bank account according to the standard settlement cycle, minus applicable platform commission and taxes.',
    termsSec6Title: '6. Account Termination',
    termsSec6Desc:
        'OKJI reserves the right to suspend or terminate partner accounts for policy violations, fraud, customer complaints, or breach of these terms.',

    // Privacy Policy EN
    privacySec1Title: '1. Information We Collect',
    privacySec1Desc:
        'We collect personal information including your full name, phone number, email address, profile picture, identity documents (Aadhaar, PAN), bank details, and geographic location to assign nearby customer service requests.',
    privacySec2Title: '2. Location Data Usage',
    privacySec2Desc:
        'We collect background and foreground location data to accurately calculate customer distance, dispatch real-time emergency service leads, and track ongoing service assignments.',
    privacySec3Title: '3. How We Use Your Data',
    privacySec3Desc:
        'Your information is utilized exclusively for partner verification, job allocation, payment settlements, and enhancing partner safety during job fulfillment.',
    privacySec4Title: '4. Data Protection & Security',
    privacySec4Desc:
        'All sensitive documents and banking records are encrypted using industry-standard SSL protocols and stored securely in compliance with applicable data privacy regulations.',
    privacySec5Title: '5. Third-Party Sharing',
    privacySec5Desc:
        'We never sell your personal information. Customer details are shared only for the purpose of completing verified service bookings.',
    privacySec6Title: '6. Contact & Data Deletion',
    privacySec6Desc:
        'You have the right to request modification or permanent deletion of your personal data by contacting our partner support team.',

    // Subscription
    subscriptionTitle: 'Subscription',
    joinLabel: 'Join ',
    premiumLabel: 'Premium',
    nowLabel: ' now!',
    subscriptionDesc:
        'Start saving big by choosing the subscription package that fits your needs',
    confirmingPayment: 'Confirming payment...',
    payNow: 'Pay now',
    paymentConfirmed: 'Payment confirmed! 🎉',
    noPackagesAvailable: 'No packages available',
    noPackageAvailable: 'No package available',
    pleaseSelectPackage: 'Please select a valid package',
    failedInitPayment: 'Failed to initiate payment',

    // Language
    selectLanguage: 'Select Language',
    chooseLanguage: 'Choose your preferred language to continue',
    continueLabel: 'Continue',
  };

  // ══════════════════════════════════════════════════════════════════════════
  // HINDI
  // ══════════════════════════════════════════════════════════════════════════
  static const Map<String, dynamic> HI = {
    // Login
    enterYourNumber: 'अपना नंबर दर्ज करें',
    getStarted: 'शुरू करें।',
    verifyNumbersMsg:
        'हम अपने समुदाय की सुरक्षा और वास्तविक संपर्क सुनिश्चित करने के लिए नंबर सत्यापित करते हैं।',
    enterMobile: 'कृपया मोबाइल नंबर दर्ज करें',
    sendVerificationCode: 'हम आपको एक सत्यापन कोड भेजेंगे।',
    getOtp: 'OTP प्राप्त करें',

    // OTP
    verifyYour: 'अपना ',
    numberLabel: 'नंबर सत्यापित करें।',
    enterCodeSentTo: 'पर भेजा गया 4-अंकीय कोड दर्ज करें',
    didntReceiveCode: 'कोड नहीं मिला?  ',
    resendCode: 'कोड पुनः भेजें',
    resendOtpIn: 'OTP पुनः भेजें',
    secLabel: 'सेकंड में',
    verifyOtp: 'OTP सत्यापित करें',
    loginSuccessful: 'लॉगिन सफल',
    loggedInSuccessfully: 'आप सफलतापूर्वक लॉग इन हो गए हैं।',
    otpSentTo: 'आपके नंबर पर OTP भेजा गया',
    somethingWentWrong: 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।',

    // Profile Setup
    partnerOnboarding: 'पार्टनर ऑनबोर्डिंग',
    profileSetupTitle: 'प्रोफ़ाइल सेटअप',
    stepOf: 'चरण',
    personalInfo: 'व्यक्तिगत जानकारी',
    addressDetails: 'पता विवरण',
    serviceLocation: 'सेवा स्थान',
    addDocuments: 'दस्तावेज़ जोड़ें',
    createBankDetails: 'बैंक विवरण बनाएं',
    uploadPhoto: 'फ़ोटो अपलोड करें',
    selectUploadOption: 'अपलोड विकल्प चुनें।',
    camera: 'कैमरा',
    gallery: 'गैलरी',
    firstNameLabel: 'पहला नाम',
    enterFirstName: 'पहला नाम दर्ज करें',
    mobileNumberLabel: 'मोबाइल नंबर',
    enterMobileNumber: 'मोबाइल नंबर दर्ज करें',
    emailIdLabel: 'ईमेल आईडी',
    emailAddressHint: 'ईमेल पता',
    selectYourCategory: 'अपनी श्रेणी चुनें',
    selectHint: 'चुनें',
    stateLabel: 'राज्य',
    cityLabel: 'शहर',
    fullAddressLabel: 'पूरा पता',
    pinCodeLabel: 'पिन कोड',
    fullNameLabel: 'पूरा नाम',
    selectServiceLocations: 'सेवा स्थान चुनें',
    aadharNumberLabel: 'आधार नंबर',
    panNumberLabel: 'PAN नंबर',
    aadharFrontLabel: 'आधार आगे',
    aadharBackLabel: 'आधार पीछे',
    panCardLabel: 'PAN कार्ड',
    beneficiaryNameLabel: 'लाभार्थी का नाम',
    accountNumberLabel: 'खाता संख्या',
    ifscCodeLabel: 'IFSC कोड',
    bankNameLabel: 'बैंक का नाम',
    branchLabel: 'शाखा',
    passbookLabel: 'पासबुक',
    submitProfile: 'प्रोफ़ाइल जमा करें',
    nextLabel: 'अगला',
    step1Saved: 'चरण 1 जानकारी सफलतापूर्वक सहेजी गई!',
    step2Saved: 'चरण 2 जानकारी सफलतापूर्वक सहेजी गई!',
    step3Saved: 'चरण 3 जानकारी सफलतापूर्वक सहेजी गई!',
    step4Saved: 'चरण 4 दस्तावेज़ सफलतापूर्वक सहेजे गए!',
    stepFailed: 'विफल',
    enterAddress: 'पूरा पता दर्ज करें',
    enterPinCode: 'पिन कोड दर्ज करें',
    enterFullName: 'पूरा नाम दर्ज करें',
    enterAadhar: 'आधार नंबर दर्ज करें',
    enterPan: 'PAN नंबर दर्ज करें',
    enterBeneficiary: 'लाभार्थी का नाम दर्ज करें',
    enterAccount: 'खाता संख्या दर्ज करें',
    confirmAccount: 'खाता संख्या की पुष्टि करें',
    enterIfsc: 'IFSC कोड दर्ज करें',
    enterBankName: 'बैंक का नाम दर्ज करें',
    enterBranch: 'शाखा का नाम दर्ज करें',
    uploadFront: 'आधार आगे अपलोड करें',
    uploadBack: 'आधार पीछे अपलोड करें',
    uploadPan: 'PAN कार्ड अपलोड करें',
    uploadPassbook: 'पासबुक अपलोड करें',
    tapToUpload: 'अपलोड करने के लिए टैप करें',
    exitRegistrationTitle: 'रजिस्ट्रेशन से बाहर निकलें?',
    exitRegistrationDesc:
        'क्या आप वाकई बाहर निकलना चाहते हैं? आपकी प्रगति सहेजी गई है और आप कभी भी जारी रख सकते हैं।',
    exitApp: 'बाहर निकलें',
    stayLabel: 'रुकें',

    // Home
    welcome: 'स्वागत',
    totalLeads: 'कुल लीड्स',
    thisWeek: 'इस सप्ताह',
    conversion: 'रूपांतरण',
    online: 'ऑनलाइन',
    offline: 'ऑफलाइन',
    pending: 'लंबित',
    accepted: 'स्वीकृत',
    completed: 'पूर्ण',
    noLeadsFound: 'कोई लीड नहीं मिली',
    noLeadsDesc: 'इस अनुभाग में अभी कोई लीड नहीं है।',
    callLabel: 'कॉल करें',
    whatsapp: 'व्हाट्सऐप',
    acceptLead: 'लीड स्वीकार करें',
    hot: 'हॉट',
    warm: 'वॉर्म',
    residential: 'आवासीय',
    errorTryAgain: 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।',

    // Profile
    profileTitle: 'प्रोफ़ाइल',
    general: 'सामान्य',
    profileSetting: 'प्रोफ़ाइल सेटिंग',
    subscription: 'सदस्यता',
    language: 'भाषा',
    manageWithdrawals: 'निकासी प्रबंधन',
    logoutLabel: 'लॉगआउट',
    logoutConfirm: 'क्या आप वाकई अपने खाते से लॉगआउट करना चाहते हैं?',
    cancelLabel: 'रद्द करें',
    termsAndConditions: 'नियम एवं शर्तें',
    privacyPolicy: 'गोपनीयता नीति',
    termsSubtitle: 'हमारे पार्टनर नियम और उपयोग समझौतों को पढ़ें',
    privacySubtitle:
        'जानें कि आपका व्यक्तिगत डेटा और गोपनीयता कैसे सुरक्षित है',
    lastUpdated: 'अंतिम अपडेट: अगस्त 2026',
    profileIncompleteTitle: 'प्रोफ़ाइल अधूरी है',
    profileIncompleteDesc:
        'प्लान सब्सक्राइब करने से पहले कृपया अपना प्रोफ़ाइल सेटअप पूरा करें।',
    completeProfile: 'प्रोफ़ाइल पूरी करें',

    // Terms & Conditions HI
    termsSec1Title: '1. नियमों की स्वीकृति',
    termsSec1Desc:
        'OKJI पार्टनर प्लेटफॉर्म पर एक सेवा भागीदार के रूप में पंजीकरण करके, आप इन नियमों और शर्तों का पालन करने के लिए सहमत होते हैं। यदि आप किसी भी हिस्से से असहमत हैं, तो आप हमारी सेवाओं का उपयोग नहीं कर सकते हैं।',
    termsSec2Title: '2. पार्टनर पात्रता और ऑनबोर्डिंग',
    termsSec2Desc:
        'पार्टनर्स को वास्तविक व्यक्तिगत पहचान, पता सत्यापन और व्यापार योग्यता प्रदान करनी होगी। गलत या अमान्य पहचान दस्तावेज (आधार, पैन, बैंक विवरण) देने पर खाता तुरंत बंद कर दिया जाएगा।',
    termsSec3Title: '3. सेवा वितरण और व्यावसायिकता',
    termsSec3Desc:
        'पार्टनर्स से अपेक्षा की जाती है कि वे स्वीकार किए गए सेवा लीड को पूरा करते समय पेशेवर आचरण, समय की पाबंदी और गुणवत्ता बनाए रखें। अनधिकृत अतिरिक्त शुल्क की मांग करना सख्त वर्जित है।',
    termsSec4Title: '4. लीड स्वीकृति और रद्दीकरण नीति',
    termsSec4Desc:
        'ग्राहक लीड स्वीकार करने के बाद बार-बार रद्द करने से खाता अस्थायी रूप से निलंबित हो सकता है या लीड आवंटन प्राथमिकता कम हो सकती है।',
    termsSec5Title: '5. भुगतान और प्लेटफॉर्म शुल्क',
    termsSec5Desc:
        'पूर्ण की गई सेवाओं का भुगतान लागू प्लेटफॉर्म कमीशन और करों को काटकर मानक निपटान चक्र के अनुसार सत्यापित पार्टनर बैंक खाते में वितरित किया जाता है।',
    termsSec6Title: '6. खाता समाप्ति',
    termsSec6Desc:
        'OKJI के पास नीति उल्लंघन, धोखाधड़ी, ग्राहक शिकायतों या इन शर्तों के उल्लंघन के लिए पार्टनर खातों को निलंबित या समाप्त करने का अधिकार सुरक्षित है।',

    // Privacy Policy HI
    privacySec1Title: '1. हमारे द्वारा एकत्रित जानकारी',
    privacySec1Desc:
        'हम आस-पास के ग्राहक सेवा अनुरोधों को आवंटित करने के लिए आपका पूरा नाम, फ़ोन नंबर, ईमेल पता, प्रोफ़ाइल फ़ोटो, पहचान दस्तावेज़ (आधार, पैन), बैंक विवरण और भौगोलिक स्थान एकत्र करते हैं।',
    privacySec2Title: '2. स्थान डेटा का उपयोग',
    privacySec2Desc:
        'हम ग्राहक दूरी की सटीक गणना करने, वास्तविक समय में आपातकालीन सेवा लीड भेजने और चल रहे कार्य को ट्रैक करने के लिए पृष्ठभूमि और अग्रभूमि स्थान डेटा एकत्र करते हैं।',
    privacySec3Title: '3. हम आपके डेटा का उपयोग कैसे करते हैं',
    privacySec3Desc:
        'आपकी जानकारी का उपयोग विशेष रूप से पार्टनर सत्यापन, कार्य आवंटन, भुगतान निपटान और कार्य के दौरान आपकी सुरक्षा बढ़ाने के लिए किया जाता है।',
    privacySec4Title: '4. डेटा सुरक्षा और संरक्षण',
    privacySec4Desc:
        'सभी संवेदनशील दस्तावेज़ और बैंकिंग रिकॉर्ड उद्योग-मानक SSL प्रोटोकॉल का उपयोग करके एन्क्रिप्ट किए गए हैं और लागू डेटा गोपनीयता नियमों के अनुसार सुरक्षित रूप से संग्रहीत हैं।',
    privacySec5Title: '5. तृतीय-पक्ष साझाकरण',
    privacySec5Desc:
        'हम आपकी व्यक्तिगत जानकारी कभी नहीं बेचते हैं। ग्राहक विवरण केवल सत्यापित सेवा बुकिंग को पूरा करने के उद्देश्य से साझा किए जाते हैं।',
    privacySec6Title: '6. संपर्क और डेटा हटाना',
    privacySec6Desc:
        'आपको हमारी पार्टनर सहायता टीम से संपर्क करके अपने व्यक्तिगत डेटा में संशोधन या स्थायी रूप से हटाने का अनुरोध करने का अधिकार है।',

    // Subscription
    subscriptionTitle: 'सदस्यता',
    joinLabel: 'जुड़ें ',
    premiumLabel: 'प्रीमियम',
    nowLabel: ' अभी!',
    subscriptionDesc: 'अपनी ज़रूरत का सदस्यता पैकेज चुनकर बचत करें',
    confirmingPayment: 'भुगतान की पुष्टि हो रही है...',
    payNow: 'अभी भुगतान करें',
    paymentConfirmed: 'भुगतान की पुष्टि हो गई! 🎉',
    noPackagesAvailable: 'कोई पैकेज उपलब्ध नहीं',
    noPackageAvailable: 'कोई पैकेज उपलब्ध नहीं है',
    pleaseSelectPackage: 'कृपया एक वैध पैकेज चुनें',
    failedInitPayment: 'भुगतान शुरू करने में विफल',

    // Language
    selectLanguage: 'भाषा चुनें',
    chooseLanguage: 'जारी रखने के लिए अपनी पसंदीदा भाषा चुनें',
    continueLabel: 'जारी रखें',
  };

  // ══════════════════════════════════════════════════════════════════════════
  // MARATHI
  // ══════════════════════════════════════════════════════════════════════════
  static const Map<String, dynamic> MR = {
    // Login
    enterYourNumber: 'तुमचा नंबर टाका',
    getStarted: 'सुरू करा.',
    verifyNumbersMsg:
        'आम्ही आमच्या समुदायाचे संरक्षण करण्यासाठी आणि खरे कनेक्शन सुनिश्चित करण्यासाठी नंबर सत्यापित करतो.',
    enterMobile: 'कृपया मोबाइल नंबर टाका',
    sendVerificationCode: 'आम्ही तुम्हाला एक सत्यापन कोड पाठवू.',
    getOtp: 'OTP मिळवा',

    // OTP
    verifyYour: 'तुमचा ',
    numberLabel: 'नंबर सत्यापित करा.',
    enterCodeSentTo: 'वर पाठवलेला 4-अंकी कोड टाका',
    didntReceiveCode: 'कोड मिळाला नाही?  ',
    resendCode: 'कोड पुन्हा पाठवा',
    resendOtpIn: 'OTP पुन्हा पाठवा',
    secLabel: 'सेकंदात',
    verifyOtp: 'OTP सत्यापित करा',
    loginSuccessful: 'लॉगिन यशस्वी',
    loggedInSuccessfully: 'तुम्ही यशस्वीरित्या लॉग इन केले आहे.',
    otpSentTo: 'तुमच्या नंबरवर OTP पाठवला',
    somethingWentWrong: 'काहीतरी चुकीचे झाले. कृपया पुन्हा प्रयत्न करा.',

    // Profile Setup
    partnerOnboarding: 'पार्टनर ऑनबोर्डिंग',
    profileSetupTitle: 'प्रोफाइल सेटअप',
    stepOf: 'पायरी',
    personalInfo: 'वैयक्तिक माहिती',
    addressDetails: 'पत्ता तपशील',
    serviceLocation: 'सेवा ठिकाण',
    addDocuments: 'कागदपत्रे जोडा',
    createBankDetails: 'बँक तपशील तयार करा',
    uploadPhoto: 'फोटो अपलोड करा',
    selectUploadOption: 'अपलोड पर्याय निवडा.',
    camera: 'कॅमेरा',
    gallery: 'गॅलरी',
    firstNameLabel: 'पहिले नाव',
    enterFirstName: 'पहिले नाव टाका',
    mobileNumberLabel: 'मोबाइल नंबर',
    enterMobileNumber: 'मोबाइल नंबर टाका',
    emailIdLabel: 'ईमेल आयडी',
    emailAddressHint: 'ईमेल पत्ता',
    selectYourCategory: 'तुमची श्रेणी निवडा',
    selectHint: 'निवडा',
    stateLabel: 'राज्य',
    cityLabel: 'शहर',
    fullAddressLabel: 'पूर्ण पत्ता',
    pinCodeLabel: 'पिन कोड',
    fullNameLabel: 'पूर्ण नाव',
    selectServiceLocations: 'सेवा ठिकाणे निवडा',
    aadharNumberLabel: 'आधार नंबर',
    panNumberLabel: 'PAN नंबर',
    aadharFrontLabel: 'आधार समोर',
    aadharBackLabel: 'आधार मागे',
    panCardLabel: 'PAN कार्ड',
    beneficiaryNameLabel: 'लाभार्थ्याचे नाव',
    accountNumberLabel: 'खाते क्रमांक',
    ifscCodeLabel: 'IFSC कोड',
    bankNameLabel: 'बँकेचे नाव',
    branchLabel: 'शाखा',
    passbookLabel: 'पासबुक',
    submitProfile: 'प्रोफाइल सबमिट करा',
    nextLabel: 'पुढे',
    step1Saved: 'पायरी 1 माहिती यशस्वीरित्या जतन केली!',
    step2Saved: 'पायरी 2 माहिती यशस्वीरित्या जतन केली!',
    step3Saved: 'पायरी 3 माहिती यशस्वीरित्या जतन केली!',
    step4Saved: 'पायरी 4 कागदपत्रे यशस्वीरित्या जतन केली!',
    stepFailed: 'अयशस्वी',
    enterAddress: 'पूर्ण पत्ता टाका',
    enterPinCode: 'पिन कोड टाका',
    enterFullName: 'पूर्ण नाव टाका',
    enterAadhar: 'आधार नंबर टाका',
    enterPan: 'PAN नंबर टाका',
    enterBeneficiary: 'लाभार्थ्याचे नाव टाका',
    enterAccount: 'खाते क्रमांक टाका',
    confirmAccount: 'खाते क्रमांक पुष्टी करा',
    enterIfsc: 'IFSC कोड टाका',
    enterBankName: 'बँकेचे नाव टाका',
    enterBranch: 'शाखेचे नाव टाका',
    uploadFront: 'आधार समोर अपलोड करा',
    uploadBack: 'आधार मागे अपलोड करा',
    uploadPan: 'PAN कार्ड अपलोड करा',
    uploadPassbook: 'पासबुक अपलोड करा',
    tapToUpload: 'अपलोड करण्यासाठी टॅप करा',
    exitRegistrationTitle: 'नोंदणीतून बाहेर पडायचे?',
    exitRegistrationDesc:
        'तुम्हाला नक्की बाहेर पडायचे आहे का? तुमची प्रगती सेव्ह केली आहे आणि तुम्ही कधीही सुरू करू शकता.',
    exitApp: 'बाहेर पडा',
    stayLabel: 'थांबा',

    // Home
    welcome: 'स्वागत आहे',
    totalLeads: 'एकूण लीड्स',
    thisWeek: 'या आठवड्यात',
    conversion: 'रूपांतरण',
    online: 'ऑनलाइन',
    offline: 'ऑफलाइन',
    pending: 'प्रलंबित',
    accepted: 'स्वीकारले',
    completed: 'पूर्ण झाले',
    noLeadsFound: 'कोणतीही लीड सापडली नाही',
    noLeadsDesc: 'या विभागात सध्या कोणतीही लीड नाही.',
    callLabel: 'कॉल करा',
    whatsapp: 'व्हॉट्सॲप',
    acceptLead: 'लीड स्वीकारा',
    hot: 'हॉट',
    warm: 'वॉर्म',
    residential: 'निवासी',
    errorTryAgain: 'काहीतरी चुकीचे झाले. कृपया पुन्हा प्रयत्न करा.',

    // Profile
    profileTitle: 'प्रोफाइल',
    general: 'सामान्य',
    profileSetting: 'प्रोफाइल सेटिंग',
    subscription: 'सदस्यता',
    language: 'भाषा',
    manageWithdrawals: 'पैसे काढण्याचे व्यवस्थापन',
    logoutLabel: 'लॉगआउट',
    logoutConfirm: 'तुम्हाला खरोखर तुमच्या खात्यातून लॉगआउट करायचे आहे का?',
    cancelLabel: 'रद्द करा',
    termsAndConditions: 'नियम आणि अटी',
    privacyPolicy: 'गोपनीयता धोरण',
    termsSubtitle: 'आमच्या पार्टनर नियम आणि वापर करार वाचा',
    privacySubtitle:
        'तुमचा वैयक्तिक डेटा आणि गोपनीयता कशी सुरक्षित आहे ते जाणून घ्या',
    lastUpdated: 'शेवटचे अद्यतन: ऑगस्ट 2026',
    profileIncompleteTitle: 'प्रोफाइल अपूर्ण आहे',
    profileIncompleteDesc:
        'प्लॅन सबस्क्राईब करण्यापूर्वी कृपया तुमचा प्रोफाइल सेटअप पूर्ण करा.',
    completeProfile: 'प्रोफाइल पूर्ण करा',

    // Terms & Conditions MR
    termsSec1Title: '1. अटींचा स्वीकार',
    termsSec1Desc:
        'OKJI पार्टनर प्लॅटफॉर्मवर सेवा भागीदार म्हणून नोंदणी करून, आपण या अटी आणि शर्तींचे पालन करण्यास सहमती दर्शवता. जर आपण कोणत्याही भागाशी असहमत असाल तर आपण आमच्या सेवा वापरू शकत नाही.',
    termsSec2Title: '2. पार्टनर पात्रता आणि ऑनबोर्डिंग',
    termsSec2Desc:
        'पार्टनर्सनी खरी वैयक्तिक ओळख, पत्ता पडताळणी आणि कौशल्य पात्रता प्रदान करणे आवश्यक आहे. चुकीची ओळखपत्रे (आधार, पॅन, बँक तपशील) दिल्यास खाते त्वरित बंद केले जाईल.',
    termsSec3Title: '3. सेवा वितरण आणि व्यावसायिकता',
    termsSec3Desc:
        'स्वीकारलेल्या सेवा लीड्स पूर्ण करताना पार्टनर्सनी व्यावसायिक वर्तन, वेळेचे पालन आणि गुणवत्ता राखणे अपेक्षित आहे. थेट रोख रक्कम घेणे किंवा अनधिकृत अतिरिक्त शुल्काची मागणी करण्यास सक्त मनाई आहे.',
    termsSec4Title: '4. लीड स्वीकृती आणि रद्दीकरण धोरण',
    termsSec4Desc:
        'ग्राहक लीड्स स्वीकारल्यानंतर वारंवार रद्द केल्यास खाते तात्पुरते निलंबित केले जाऊ शकते किंवा लीड वाटप प्राधान्य कमी केले जाऊ शकते.',
    termsSec5Title: '5. पेआउट आणि प्लॅटफॉर्म शुल्क',
    termsSec5Desc:
        'पूर्ण झालेल्या सेवांचे पेआउट लागू प्लॅटफॉर्म कमिशन आणि कर वजा करून मानक सेटलमेंट चक्रानुसार सत्यापित पार्टनर बँक खात्यात वितरित केले जाते.',
    termsSec6Title: '6. खाते समाप्ती',
    termsSec6Desc:
        'धोरणांचे उल्लंघन, फसवणूक, ग्राहकांच्या तक्रारी किंवा या अटींचा भंग केल्याबद्दल पार्टनर खाती निलंबित किंवा समाप्त करण्याचा अधिकार OKJI कडे राखीव आहे.',

    // Privacy Policy MR
    privacySec1Title: '1. आम्ही गोळा करतो ती माहिती',
    privacySec1Desc:
        'आम्ही जवळच्या ग्राहक सेवा विनंत्या वाटप करण्यासाठी तुमचे पूर्ण नाव, फोन नंबर, ईमेल पत्ता, प्रोफाइल फोटो, ओळखपत्रे (आधार, पॅन), बँक तपशील आणि भौगोलिक स्थान गोळा करतो.',
    privacySec2Title: '2. स्थान डेटाचा वापर',
    privacySec2Desc:
        'ग्राहकाचे अंतर अचूकपणे मोजण्यासाठी, रिअल-टाइम आपत्कालीन सेवा लीड्स पाठवण्यासाठी आणि चालू असलेल्या कामाचा मागोवा घेण्यासाठी आम्ही बॅकग्राउंड आणि फोरग्राउंड स्थान डेटा गोळा करतो.',
    privacySec3Title: '3. आम्ही तुमचा डेटा कसा वापरतो',
    privacySec3Desc:
        'तुमची माहिती केवळ पार्टनर पडताळणी, काम वाटप, पेमेंट सेटलमेंट आणि काम पूर्ण करताना सुरक्षितता वाढवण्यासाठी वापरली जाते.',
    privacySec4Title: '4. डेटा संरक्षण आणि सुरक्षा',
    privacySec4Desc:
        'सर्व संवेदनशील कागदपत्रे आणि बँकिंग नोंदी उद्योग-मानक SSL प्रोटोकॉल वापरून एनक्रिप्ट केल्या जातात आणि लागू डेटा गोपनीयता नियमांनुसार सुरक्षितपणे संग्रहित केल्या जातात.',
    privacySec5Title: '5. तृतीय-पक्ष सामायिकरण',
    privacySec5Desc:
        'आम्ही तुमची वैयक्तिक माहिती कधीही विकत नाही. ग्राहकांचे तपशील केवळ सत्यापित सेवा बुकिंग पूर्ण करण्याच्या उद्देशाने सामायिक केले जातात.',
    privacySec6Title: '6. संपर्क आणि डेटा हटवणे',
    privacySec6Desc:
        'आमच्या पार्टनर सपोर्ट टीमशी संपर्क साधून तुम्हाला तुमच्या वैयक्तिक डेटामध्ये बदल करण्याची किंवा तो कायमचा हटवण्याची विनंती करण्याचा अधिकार आहे.',

    // Subscription
    subscriptionTitle: 'सदस्यता',
    joinLabel: 'सामील व्हा ',
    premiumLabel: 'प्रीमियम',
    nowLabel: ' आता!',
    subscriptionDesc: 'तुमच्या गरजेनुसार सदस्यता पॅकेज निवडून बचत करा',
    confirmingPayment: 'पेमेंट निश्चित केले जात आहे...',
    payNow: 'आता पेमेंट करा',
    paymentConfirmed: 'पेमेंट निश्चित झाले! 🎉',
    noPackagesAvailable: 'कोणतेही पॅकेज उपलब्ध नाही',
    noPackageAvailable: 'कोणतेही पॅकेज उपलब्ध नाही',
    pleaseSelectPackage: 'कृपया वैध पॅकेज निवडा',
    failedInitPayment: 'पेमेंट सुरू करण्यात अयशस्वी',

    // Language
    selectLanguage: 'भाषा निवडा',
    chooseLanguage: 'पुढे जाण्यासाठी तुमची पसंतीची भाषा निवडा',
    continueLabel: 'पुढे चला',
  };
}
