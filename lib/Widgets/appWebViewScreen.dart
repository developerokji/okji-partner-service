import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AppWebViewScreen extends StatefulWidget {
  final String title;
  final String url;

  const AppWebViewScreen({
    super.key,
    required this.title,
    required this.url,
  });

  @override
  State<AppWebViewScreen> createState() => _AppWebViewScreenState();
}

class _AppWebViewScreenState extends State<AppWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  int _progress = 0;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                _progress = progress;
                if (progress >= 100) {
                  _isLoading = false;
                }
              });
            }
          },
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            if (error.isForMainFrame ?? true) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                  _hasError = true;
                });
              }
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          leading: Center(
            child: InkWell(
              onTap: () async {
                if (await _controller.canGoBack()) {
                  await _controller.goBack();
                } else {
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: appWhiteContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: appGreyBorderColor),
                ),
                child: const Icon(
                  Icons.chevron_left,
                  color: Colors.black87,
                  size: 24,
                ),
              ),
            ),
          ),
          title: Text(
            widget.title,
            style: GoogleFonts.poppins(
              fontSize: 18 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
              color: blackText,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.black87, size: 22),
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isLoading = true;
                });
                _controller.reload();
              },
            ),
            const SizedBox(width: 8),
          ],
          bottom: _isLoading
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(
                    value: _progress > 0 ? _progress / 100 : null,
                    color: appRedColor,
                    backgroundColor: softPinkBg,
                    minHeight: 3,
                  ),
                )
              : null,
        ),
        body: SafeArea(
          child: _hasError ? _buildErrorView() : WebViewWidget(controller: _controller),
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: softPinkBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 48,
                color: appRedColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Unable to load page",
              style: GoogleFonts.poppins(
                fontSize: 18 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
                color: blackText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Please check your internet connection and try again.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13 / Constant.getTextScale(context),
                color: textGrey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isLoading = true;
                });
                _controller.reload();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: appRedColor,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Retry",
                style: GoogleFonts.poppins(
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                  color: whiteText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
