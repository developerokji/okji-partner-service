package com.partner.okji

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onResume() {
        super.onResume()
        LeadAlertReceiver.stopAlert()
    }
}
