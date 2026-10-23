import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Model/CategoryModel.dart';
import 'package:okji_partner_service/Model/StateModel.dart';
import 'package:okji_partner_service/Model/CityModel.dart';
import 'package:okji_partner_service/Model/ServiceLocationModel.dart';
import 'package:okji_partner_service/Screens/Auth/ProfileSetup/profileSetupBloc.dart';
import 'package:okji_partner_service/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:okji_partner_service/Widgets/appSnackBar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileSetup extends StatefulWidget {
  const ProfileSetup({super.key});

  @override
  State<ProfileSetup> createState() => _ProfileSetupState();
}

class _ProfileSetupState extends State<ProfileSetup> {
  int currentStep = 1;
  static const int totalSteps = 5;

  String isOnboard = "True";

  StateModel? selectedState;
  List<StateModel> stateModel = [];

  String? selectedService;
  List<ServiceLocationModel> serviceLocationList = [];
  List<String> selectedServices = [];

  CategoryModel? selectedCategory;
  List<CategoryModel> categoryModel = [];

  CityModel? selectedCity;
  List<CityModel> cityModel = [];

  TextEditingController firstNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController businessNameController = TextEditingController();
  TextEditingController pinCodeController = TextEditingController();
  TextEditingController gstController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController aadharController = TextEditingController();
  TextEditingController panController = TextEditingController();
  TextEditingController beneficiaryController = TextEditingController();
  TextEditingController accountNoController = TextEditingController();
  TextEditingController confirmAccountNoController = TextEditingController();
  TextEditingController ifscController = TextEditingController();
  TextEditingController bankNameController = TextEditingController();
  TextEditingController branchController = TextEditingController();

  File? profileImage;
  File? aadharFrontImage;
  File? aadharBackImage;
  File? panImage;
  File? uploadedPassbookImage;

  ProfileSetupBloc profileSetupBloc = ProfileSetupBloc();

  bool isLoading = false;

  String houseFlat = "Good Homes";
  String landmark = "Lotus petrol Pump";
  double latitude = 19.141563746628126;
  double longitude = 72.83111743299743;
  bool isDefault = false;
  String tag = "Home";

  @override
  void initState() {
    super.initState();
    _loadSavedStep();
    profileSetupBloc.add(ProfileSetupLoadEvent());
  }

  Future<void> _loadSavedStep() async {
    final prefs = await SharedPreferences.getInstance();
    final int? savedStep = prefs.getInt('profileSetupCurrentStep');
    if (savedStep != null && savedStep >= 1 && savedStep <= totalSteps) {
      if (mounted) {
        setState(() {
          currentStep = savedStep;
        });
      }
    }
  }

  Future<void> _saveCurrentStep(int step) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('profileSetupCurrentStep', step);
  }

  void _handleBackPress() {
    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
      _saveCurrentStep(currentStep);
    } else {
      _showExitConfirmationDialog();
    }
  }

  void _showExitConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          backgroundColor: appWhiteContainer,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.exit_to_app_rounded,
                    color: Colors.deepOrange,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  context.formatString(AppLocale.exitRegistrationTitle, []),
                  style: GoogleFonts.poppins(
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                    color: blackText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.formatString(AppLocale.exitRegistrationDesc, []),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: borderGrey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          context.formatString(AppLocale.stayLabel, []),
                          style: GoogleFonts.poppins(
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w500,
                            color: blackText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          SystemNavigator.pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF001A2C),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          context.formatString(AppLocale.exitApp, []),
                          style: GoogleFonts.poppins(
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                            color: whiteText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: BlocProvider(
        create: (context) => profileSetupBloc,
        child: BlocListener<ProfileSetupBloc, ProfileSetupState>(
          listener: (context, state) {
            if (state is ProfileSetupLoadingState) {
              setState(() {
                isLoading = true;
              });
            }

            if (state is ProfileSetupLoadedState) {
              setState(() {
                categoryModel = state.serviceModel;
                stateModel = state.stateModel;
                serviceLocationList = state.serviceLocationModel;
                isLoading = false;
              });
            }

            if (state is ProfileSetupServiceLocationsLoadedState) {
              setState(() {
                serviceLocationList = state.serviceLocationModel;
              });
            }

            if (state is ProfileSetupCitiesLoadedState) {
              setState(() {
                cityModel = state.cityModel;
                selectedCity = null;
              });
            }

            if (state is ProfileSetupStepOneSubmittedState) {
              setState(() {
                isLoading = false;
                currentStep = 2;
              });
              _saveCurrentStep(2);
              AppSnackBar.showSuccess(
                context,
                message: context.formatString(AppLocale.step1Saved, []),
              );
            }

            if (state is ProfileSetupStepOneSubmitFailureState) {
              setState(() {
                isLoading = false;
              });
              AppSnackBar.showError(
                context,
                message:
                    '${context.formatString(AppLocale.stepFailed, [])}: ${state.errorMessage}',
              );
            }

            if (state is ProfileSetupStepTwoSubmittedState) {
              setState(() {
                isLoading = false;
                currentStep = 3;
              });
              _saveCurrentStep(3);
              AppSnackBar.showSuccess(
                context,
                message: context.formatString(AppLocale.step2Saved, []),
              );
            }

            if (state is ProfileSetupStepTwoSubmitFailureState) {
              setState(() {
                isLoading = false;
              });
              AppSnackBar.showError(
                context,
                message:
                    '${context.formatString(AppLocale.stepFailed, [])}: ${state.errorMessage}',
              );
            }

            if (state is ProfileSetupStepThreeSubmittedState) {
              setState(() {
                isLoading = false;
                currentStep = 4;
              });
              _saveCurrentStep(4);
              AppSnackBar.showSuccess(
                context,
                message: context.formatString(AppLocale.step3Saved, []),
              );
            }

            if (state is ProfileSetupStepThreeSubmitFailureState) {
              setState(() {
                isLoading = false;
              });
              AppSnackBar.showError(
                context,
                message:
                    '${context.formatString(AppLocale.stepFailed, [])}: ${state.errorMessage}',
              );
            }

            if (state is ProfileSetupStepFourSubmittedState) {
              setState(() {
                isLoading = false;
                currentStep = 5;
              });
              _saveCurrentStep(5);
              AppSnackBar.showSuccess(
                context,
                message: context.formatString(AppLocale.step4Saved, []),
              );
            }

            if (state is ProfileSetupStepFourSubmitFailureState) {
              setState(() {
                isLoading = false;
              });
              AppSnackBar.showError(
                context,
                message:
                    '${context.formatString(AppLocale.stepFailed, [])}: ${state.errorMessage}',
              );
            }

            if (state is ProfileSetupStepFiveSubmittedState) {
              setState(() {
                isLoading = false;
              });
              SharedPreferences.getInstance().then((prefs) {
                prefs.remove('profileSetupCurrentStep');
                prefs.setString('stepFive', 'step_5');
              });
              showSuccessDialog();
            }

            if (state is ProfileSetupStepFiveSubmitFailureState) {
              setState(() {
                isLoading = false;
              });
              AppSnackBar.showError(
                context,
                message:
                    '${context.formatString(AppLocale.stepFailed, [])}: ${state.errorMessage}',
              );
            }
          },
          child: BlocBuilder<ProfileSetupBloc, ProfileSetupState>(
            builder: (context, state) {
              return Scaffold(
                backgroundColor: whiteText,
                appBar: AppBar(
                  backgroundColor: whiteText,
                  surfaceTintColor: whiteText,
                  leading: IconButton(
                    onPressed: _handleBackPress,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  title: Text(
                    currentStep == 1
                        ? context.formatString(AppLocale.partnerOnboarding, [])
                        : context.formatString(AppLocale.profileSetupTitle, []),
                    style: TextStyle(
                      fontFamily: "BasisGrotesqueArabicProRegular",
                      fontSize: 18 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                      color: blackText,
                    ),
                  ),
                  centerTitle: true,
                ),
                body: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      stepHeader(context),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              form(context),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: SafeArea(
                  child: Container(
                    color: whiteText,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                    child: SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF001A2C),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: isLoading
                            ? null
                            : () {
                                if (currentStep == 1) {
                                  profileSetupBloc.add(
                                    ProfileSetupSubmitStepOneEvent(
                                      name: firstNameController.text.trim(),
                                      email: emailController.text.trim(),
                                      categoryId: selectedCategory?.id ?? 0,
                                      avatar: profileImage,
                                    ),
                                  );
                                } else if (currentStep == 2) {
                                  profileSetupBloc.add(
                                    ProfileSetupSubmitStepTwoEvent(
                                      state: selectedState?.name ?? '',
                                      city: selectedCity?.city ?? '',
                                      address: addressController.text.trim(),
                                      pincode: pinCodeController.text.trim(),
                                      houseFlat: houseFlat,
                                      landmark: landmark,
                                      latitude: latitude,
                                      longitude: longitude,
                                      isDefault: isDefault,
                                      tag: tag,
                                    ),
                                  );
                                } else if (currentStep == 3) {
                                  profileSetupBloc.add(
                                    ProfileSetupSubmitStepThreeEvent(
                                      services: selectedServices,
                                    ),
                                  );
                                } else if (currentStep == 4) {
                                  profileSetupBloc.add(
                                    ProfileSetupSubmitStepFourEvent(
                                      aadharNumber: aadharController.text
                                          .trim(),
                                      panNumber: panController.text.trim(),
                                      aadharFront: aadharFrontImage,
                                      aadharBack: aadharBackImage,
                                      panImage: panImage,
                                    ),
                                  );
                                } else if (currentStep == 5) {
                                  profileSetupBloc.add(
                                    ProfileSetupSubmitStepFiveEvent(
                                      beneficiaryName: beneficiaryController
                                          .text
                                          .trim(),
                                      accountNumber: accountNoController.text
                                          .trim(),
                                      ifscCode: ifscController.text.trim(),
                                      bankName: bankNameController.text.trim(),
                                      branch: branchController.text.trim(),
                                      passbookImage: uploadedPassbookImage,
                                      isOnboard: isOnboard,
                                    ),
                                  );
                                } else if (currentStep < totalSteps) {
                                  setState(() {
                                    currentStep++;
                                  });
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          BottomNavBar(
                                            selectedIndex: 0,
                                          ),
                                    ),
                                  );
                                }
                              },
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                currentStep == totalSteps
                                    ? context.formatString(
                                        AppLocale.submitProfile,
                                        [],
                                      )
                                    : context.formatString(
                                        AppLocale.nextLabel,
                                        [],
                                      ),
                                style: GoogleFonts.dmSans(
                                  fontSize: 16 / Constant.getTextScale(context),
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget form(BuildContext context) {
    if (currentStep == 1) return stepOne(context);
    if (currentStep == 2) return stepTwo(context);
    if (currentStep == 3) return stepThree(context);
    if (currentStep == 4) return stepFour(context);
    return stepFive(context);
  }

  Widget stepHeader(BuildContext context) {
    double progress = currentStep / totalSteps;

    String stepTitle = "";
    if (currentStep == 1) {
      stepTitle = context.formatString(AppLocale.personalInfo, []);
    } else if (currentStep == 2) {
      stepTitle = context.formatString(AppLocale.addressDetails, []);
    } else if (currentStep == 3) {
      stepTitle = context.formatString(AppLocale.serviceLocation, []);
    } else if (currentStep == 4) {
      stepTitle = context.formatString(AppLocale.addDocuments, []);
    } else {
      stepTitle = context.formatString(AppLocale.createBankDetails, []);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Step $currentStep of $totalSteps",
              style: TextStyle(
                fontSize: 14 / Constant.getTextScale(context),
                color: blackText,
              ),
            ),
            const Spacer(),
            Container(
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                stepTitle,
                style: TextStyle(
                  fontSize: 12 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Stack(
          children: [
            Container(
              height: 6,
              width: double.infinity,
              decoration: BoxDecoration(
                color: lightGreyBorderColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget stepOne(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8.0),
        profileImageSection(),
        const SizedBox(height: 14.0),
        firstName(context),
        const SizedBox(height: 12.0),
        emailAddress(context),
        const SizedBox(height: 12.0),
        categoryDropdown(context),
      ],
    );
  }

  Widget stepTwo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8.0),
        stateDropdown(context),
        const SizedBox(height: 12.0),
        cityDropdown(context),
        const SizedBox(height: 12.0),
        fullAddressName(context),
        const SizedBox(height: 12.0),
        pinCode(context),
      ],
    );
  }

  Widget stepThree(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          context.formatString(AppLocale.selectServiceLocations, []),
          style: GoogleFonts.plusJakartaSans(
            color: blackText,
            fontSize: 16 / Constant.getTextScale(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        if (serviceLocationList.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Text(
                'No service locations found',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14 / Constant.getTextScale(context),
                  color: textGrey,
                ),
              ),
            ),
          )
        else
          Wrap(
            spacing: 10.0,
            runSpacing: 10.0,
            children: serviceLocationList.map((location) {
              final service = location.localityName;
              final isSelected = selectedServices.contains(service);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      selectedServices.remove(service);
                    } else {
                      selectedServices.add(service);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF001A2C)
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF001A2C)
                          : appGreyBorderColor,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(
                      30.0,
                    ), // circular corners as requested
                  ),
                  child: Text(
                    service,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : blackText,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget stepFour(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        aadharNumber(context),
        const SizedBox(height: 12),
        panNumber(context),
        const SizedBox(height: 12),
        aadharFrontUpload(context),
        const SizedBox(height: 12),
        aadharBackUpload(context),
        const SizedBox(height: 12),
        panUpload(context),
      ],
    );
  }

  Widget stepFive(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        beneficiaryName(context),
        const SizedBox(height: 12),
        accountNumber(context),
        const SizedBox(height: 12),
        ifscNumber(context),
        const SizedBox(height: 12),
        bankName(context),
        const SizedBox(height: 12),
        branchName(context),
        const SizedBox(height: 12),
        passbookUpload(context),
      ],
    );
  }

  // First Step
  Widget profileImageSection() {
    return Center(
      child: GestureDetector(
        onTap: () {
          bottomSheetForProfileImage();
        },
        child: Column(
          children: [
            profileImage != null
                ? Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: FileImage(profileImage!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                : Image.asset('Images/uploadPhoto.png', scale: 4),
            const SizedBox(height: 4),
            Text(
              context.formatString(AppLocale.uploadPhoto, []),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
                color: blackText,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget firstName(BuildContext context) {
    return commonTextField(
      context: context,
      title: context.formatString(AppLocale.firstNameLabel, []),
      hintText: context.formatString(AppLocale.enterFirstName, []),
      controller: firstNameController,
      isRequired: true,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
      ],
    );
  }

  Widget emailAddress(BuildContext context) {
    return commonTextField(
      context: context,
      title: context.formatString(AppLocale.emailIdLabel, []),
      hintText: context.formatString(AppLocale.emailAddressHint, []),
      controller: emailController,
      isRequired: true,
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget businessName(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Business Name',
      hintText: 'Enter business name',
      isRequired: true,
    );
  }

  Widget categoryDropdown(BuildContext context) {
    return commonDropdown(
      context: context,
      title: context.formatString(AppLocale.selectYourCategory, []),
      hintText: context.formatString(AppLocale.selectHint, []),
      value: selectedCategory?.name,
      items: categoryModel.map((e) => e.name).toList(),
      onChanged: (String? value) {
        setState(() {
          selectedCategory = categoryModel.firstWhere(
            (element) => element.name == value,
          );
        });
      },
    );
  }

  Future<dynamic> bottomSheetForProfileImage() {
    return showModalBottomSheet(
      backgroundColor: appWhiteContainer,
      context: context,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height / 7,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    context.formatString(AppLocale.selectUploadOption, []),
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.black,
                      fontSize: 16 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            getProfileImageFromCamera();
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: appPrimaryButtonColor),
                              color: appWhiteContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                12,
                                10,
                                12,
                              ),
                              child: Center(
                                child: Text(
                                  context.formatString(AppLocale.camera, []),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: appPrimaryButtonColor,
                                    fontSize:
                                        16 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            getProfileImageFromGallery();
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: appPrimaryButtonColor),
                              color: appWhiteContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                12,
                                10,
                                12,
                              ),
                              child: Center(
                                child: Text(
                                  context.formatString(AppLocale.gallery, []),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: appPrimaryButtonColor,
                                    fontSize:
                                        16 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future getProfileImageFromCamera() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );

      if (image == null) return;

      final imageTemp = File(image.path);

      setState(() => profileImage = imageTemp);
    } on PlatformException catch (e) {
      print('Failed to pick image: $e');
    }
  }

  Future getProfileImageFromGallery() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );

      if (image == null) return;

      final imageTemp = File(image.path);

      setState(() => profileImage = imageTemp);
    } on PlatformException catch (e) {
      print('Failed to pick image: $e');
    }
  }

  // Step two
  Widget stateDropdown(BuildContext context) {
    return commonDropdown(
      context: context,
      title: 'State',
      hintText: 'Select',
      value: selectedState?.name,
      items: stateModel.map((e) => e.name).toList(),
      onChanged: (String? value) {
        setState(() {
          selectedState = stateModel.firstWhere(
            (element) => element.name == value,
          );
          if (selectedState != null) {
            profileSetupBloc.add(
              ProfileSetupLoadCitiesEvent(selectedState!.id),
            );
          }
        });
      },
    );
  }

  Widget cityDropdown(BuildContext context) {
    return commonDropdown(
      context: context,
      title: 'City',
      hintText: 'Select',
      value: selectedCity?.city,
      items: cityModel.map((e) => e.city).toList(),
      onChanged: (String? value) {
        setState(() {
          selectedCity = cityModel.firstWhere(
            (element) => element.city == value,
          );
        });
      },
    );
  }

  Widget fullAddressName(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Full Address',
      hintText: 'Enter full address',
      controller: addressController,
      isRequired: true,
    );
  }

  Widget pinCode(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Pin code',
      hintText: 'Enter pin code',
      controller: pinCodeController,
      isRequired: true,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
    );
  }

  // Step three
  Widget serviceDropdown(BuildContext context) {
    return commonDropdown(
      context: context,
      title: 'Service',
      hintText: 'Select',
      value: selectedService,
      items: serviceLocationList.map((e) => e.localityName).toList(),
      onChanged: (value) {
        setState(() {
          selectedService = value;
        });
      },
    );
  }

  // Step Four
  Widget aadharNumber(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Aadhar Number',
      hintText: 'Enter aadhar number',
      controller: aadharController,
      isRequired: true,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(12),
      ],
    );
  }

  Widget panNumber(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Pan Number',
      hintText: 'Enter PAN number',
      controller: panController,
      isRequired: true,
      textCapitalization: TextCapitalization.characters,
      inputFormatters: [LengthLimitingTextInputFormatter(10)],
    );
  }

  Widget aadharFrontUpload(BuildContext context) {
    return uploadBox(
      context: context,
      title: 'Aadhar Front Upload',
      file: aadharFrontImage,
      onTap: () {
        pickImageFor((file) {
          setState(() {
            aadharFrontImage = file;
          });
        });
      },
    );
  }

  Widget aadharBackUpload(BuildContext context) {
    return uploadBox(
      context: context,
      title: 'Aadhar Back Upload',
      file: aadharBackImage,
      onTap: () {
        pickImageFor((file) {
          setState(() {
            aadharBackImage = file;
          });
        });
      },
    );
  }

  Widget panUpload(BuildContext context) {
    return uploadBox(
      context: context,
      title: 'Pan Upload',
      file: panImage,
      onTap: () {
        pickImageFor((file) {
          setState(() {
            panImage = file;
          });
        });
      },
    );
  }

  // Step five
  Widget beneficiaryName(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Beneficiary Name',
      hintText: 'Enter beneficiary name',
      controller: beneficiaryController,
      isRequired: true,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
      ],
    );
  }

  Widget accountNumber(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Account Number',
      hintText: 'Enter account number',
      controller: accountNoController,
      isRequired: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  Widget ifscNumber(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'IFSC Code',
      hintText: 'Enter IFSC code',
      controller: ifscController,
      isRequired: true,
      textCapitalization: TextCapitalization.characters,
    );
  }

  Widget bankName(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Bank Name',
      hintText: 'Enter bank name',
      controller: bankNameController,
      isRequired: true,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
      ],
    );
  }

  Widget branchName(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Branch Name',
      hintText: 'Enter branch name',
      controller: branchController,
      isRequired: true,
    );
  }

  Widget passbookUpload(BuildContext context) {
    return uploadBox(
      context: context,
      title: 'Passbook Upload',
      file: uploadedPassbookImage,
      onTap: () {
        bottomSheetForPassbook();
      },
    );
  }

  Future<dynamic> bottomSheetForPassbook() {
    return showModalBottomSheet(
      backgroundColor: appWhiteContainer,
      context: context,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height / 7,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    "Select Upload Option.",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.black,
                      fontSize: 16 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            getPassbookFromCamera();
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: appPrimaryButtonColor),
                              color: appWhiteContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                12,
                                10,
                                12,
                              ),
                              child: Center(
                                child: Text(
                                  "Camera",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: appPrimaryButtonColor,
                                    fontSize:
                                        16 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            getPassbookFromGallery();
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: appPrimaryButtonColor),
                              color: appWhiteContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                12,
                                10,
                                12,
                              ),
                              child: Center(
                                child: Text(
                                  "Gallery",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: appPrimaryButtonColor,
                                    fontSize:
                                        16 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future getPassbookFromCamera() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );

      if (image == null) return;

      final imageTemp = File(image.path);

      setState(() => uploadedPassbookImage = imageTemp);
    } on PlatformException catch (e) {
      print('Failed to pick image: $e');
    }
  }

  Future getPassbookFromGallery() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );

      if (image == null) return;

      final imageTemp = File(image.path);

      setState(() => uploadedPassbookImage = imageTemp);
    } on PlatformException catch (e) {
      print('Failed to pick image: $e');
    }
  }

  Widget confirmAccountNumber(BuildContext context) {
    return commonTextField(
      context: context,
      title: 'Confirm Account Number',
      hintText: 'Confirm account number',
      controller: confirmAccountNoController,
      isRequired: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  Widget commonTextField({
    required BuildContext context,
    required String title,
    required String hintText,
    TextEditingController? controller,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: 1),
              Text(
                '*',
                style: GoogleFonts.plusJakartaSans(
                  color: appOrangeTextColor,
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          onChanged: (value) {
            print(value);
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: appLightGreyContainer,
            hintText: hintText,
            hintStyle: GoogleFonts.plusJakartaSans(
              color: appNeutralGrey400TextColor,
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget commonDropdown({
    required BuildContext context,
    required String title,
    required String hintText,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: appOrangeTextColor,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w400,
                  color: appBlackTextColor,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          hint: Text(
            hintText,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
              color: appBlackTextColor,
            ),
          ),
          icon: const Icon(Icons.keyboard_arrow_down),
          decoration: InputDecoration(
            filled: true,
            fillColor: appLightGreyContainer,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget uploadBox({
    required BuildContext context,
    required String title,
    required File? file,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: appOrangeTextColor,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        DottedBorder(
          radius: const Radius.circular(10),
          dashPattern: const [4, 3],
          color: const Color(0xFFBFC3D3),
          strokeWidth: 1,
          child: Container(
            color: appLightGreyContainer,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    file != null
                        ? file.path.split('/').last
                        : "No file selected",
                    style: GoogleFonts.dmSans(
                      color: blackText,
                      fontSize: 14 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.transparent,
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'Images/download.png',
                      height: 20,
                      width: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void pickImageFor(Function(File) onImagePicked) {
    showModalBottomSheet(
      backgroundColor: appWhiteContainer,
      context: context,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height / 7,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    "Select Upload Option.",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.black,
                      fontSize: 16 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.pop(context);
                            try {
                              final image = await ImagePicker().pickImage(
                                source: ImageSource.camera,
                                maxWidth: 1024,
                                maxHeight: 1024,
                                imageQuality: 70,
                              );
                              if (image != null) {
                                onImagePicked(File(image.path));
                              }
                            } catch (e) {
                              print('Failed to pick image: $e');
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: appPrimaryButtonColor),
                              color: appWhiteContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                12,
                                10,
                                12,
                              ),
                              child: Center(
                                child: Text(
                                  "Camera",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: appPrimaryButtonColor,
                                    fontSize:
                                        16 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.pop(context);
                            try {
                              final image = await ImagePicker().pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 1024,
                                maxHeight: 1024,
                                imageQuality: 70,
                              );
                              if (image != null) {
                                onImagePicked(File(image.path));
                              }
                            } catch (e) {
                              print('Failed to pick image: $e');
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: appPrimaryButtonColor),
                              color: appWhiteContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                12,
                                10,
                                12,
                              ),
                              child: Center(
                                child: Text(
                                  "Gallery",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: appPrimaryButtonColor,
                                    fontSize:
                                        16 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 64),
                const SizedBox(height: 16),
                Text(
                  'Profile Setup Complete!',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: blackText,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your profile has been created successfully. Welcome aboard!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF001A2C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BottomNavBar(selectedIndex: 0),
                        ),
                        (route) => false,
                      );
                    },
                    child: Text(
                      'Go to Dashboard',
                      style: GoogleFonts.dmSans(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
