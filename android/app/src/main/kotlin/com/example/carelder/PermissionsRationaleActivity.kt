
package com.example.carelder

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class PermissionsRationaleActivity : Activity() {

    companion object {
        // Replace this with CaringMate's published privacy policy URL.
        private const val PRIVACY_POLICY_URL = ""
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 48, 48, 48)
            gravity = Gravity.CENTER_VERTICAL
        }

        val heading = TextView(this).apply {
            text = "CaringMate Health Data Permissions"
            textSize = 23f
            setTypeface(null, android.graphics.Typeface.BOLD)
        }

        val explanation = TextView(this).apply {
            text = """
                CaringMate requests access to selected health information through Android Health Connect.

                This access allows CaringMate to provide health-related features, including:

                • Daily step tracking
                • Heart rate information
                • Distance and activity information
                • Active calories
                • Sleep information
                • Blood pressure information
                • Mindfulness information, where supported

                You control which permissions you grant. You can deny individual permissions or revoke access later.

                CaringMate uses Firebase Firestore for application data. Health information is transmitted to or stored in Firestore only if the relevant app functionality is configured to sync that information.

                Please review CaringMate's privacy policy to understand what information is collected, how it is used, stored, and shared.
            """.trimIndent()
            textSize = 16f
            setPadding(0, 32, 0, 32)
        }

        val privacyButton = Button(this).apply {
            text = "View Privacy Policy"

            visibility = if (PRIVACY_POLICY_URL.isNotBlank()) {
                android.view.View.VISIBLE
            } else {
                android.view.View.GONE
            }

            setOnClickListener {
                if (PRIVACY_POLICY_URL.isNotBlank()) {
                    startActivity(
                        Intent(
                            Intent.ACTION_VIEW,
                            Uri.parse(PRIVACY_POLICY_URL)
                        )
                    )
                }
            }
        }

        val closeButton = Button(this).apply {
            text = "Close"
            setOnClickListener {
                finish()
            }
        }

        content.addView(heading)
        content.addView(explanation)
        content.addView(privacyButton)
        content.addView(closeButton)

        val scrollView = ScrollView(this).apply {
            addView(content)
        }

        setContentView(scrollView)
    }
}
