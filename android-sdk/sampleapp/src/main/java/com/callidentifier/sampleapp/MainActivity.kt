package com.callidentifier.sampleapp

import android.os.Bundle
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import com.callidentifier.sampleapp.databinding.ActivityMainBinding
import com.callidentifier.sdk.CallIdentifierSDK
import com.callidentifier.sdk.PermissionHelper

/**
 * Main activity demonstrating CallIdentifierSDK integration
 */
class MainActivity : AppCompatActivity() {
    
    private lateinit var binding: ActivityMainBinding
    private lateinit var permissionHelper: PermissionHelper
    private lateinit var sdk: CallIdentifierSDK
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)
        
        // Initialize
        sdk = CallIdentifierSDK.getInstance()
        permissionHelper = PermissionHelper(this)
        
        setupUI()
        updateStatus()
    }
    
    private fun setupUI() {
        // Request Permissions button
        binding.btnRequestPermissions.setOnClickListener {
            permissionHelper.requestPermissions()
        }
        
        // Check Status button
        binding.btnCheckStatus.setOnClickListener {
            updateStatus()
            Toast.makeText(this, "Status updated", Toast.LENGTH_SHORT).show()
        }
        
        // Test Number button
        binding.btnTestNumber.setOnClickListener {
            showTestNumberDialog()
        }
        
        // View Details button
        binding.btnViewDetails.setOnClickListener {
            showPermissionDetails()
        }
    }
    
    private fun updateStatus() {
        val config = sdk.configuration
        val permissionStatus = sdk.getPermissionStatus()
        
        // Update configuration display
        binding.tvAppName.text = config.appName
        binding.tvSupportNumber.text = config.customerSupportNumber
        binding.tvSupportLabel.text = config.customerSupportLabel
        binding.tvSupportMessage.text = config.getSupportMessage()
        
        // Update permission status
        if (permissionStatus.allGranted) {
            binding.tvPermissionStatus.text = "✓ All Permissions Granted"
            binding.tvPermissionStatus.setTextColor(getColor(android.R.color.holo_green_dark))
            binding.tvPermissionDetails.text = "Call detection is active and ready"
            binding.btnRequestPermissions.isEnabled = false
            binding.btnRequestPermissions.alpha = 0.5f
        } else {
            binding.tvPermissionStatus.text = permissionStatus.getStatusMessage()
            binding.tvPermissionStatus.setTextColor(getColor(android.R.color.holo_orange_dark))
            binding.tvPermissionDetails.text = 
                "Grant permissions to enable call detection\n\n" +
                "Denied: ${permissionStatus.deniedPermissions.joinToString(", ") { 
                    it.substringAfterLast('.')
                }}"
            binding.btnRequestPermissions.isEnabled = true
            binding.btnRequestPermissions.alpha = 1.0f
        }
    }
    
    private fun showTestNumberDialog() {
        val builder = AlertDialog.Builder(this)
        builder.setTitle("Test Phone Number")
        
        val input = android.widget.EditText(this)
        input.hint = "Enter phone number"
        input.setText("+1234567890")
        builder.setView(input)
        
        builder.setPositiveButton("Test") { _, _ ->
            val phoneNumber = input.text.toString()
            val isSupport = sdk.isCustomerSupportNumber(phoneNumber)
            
            val result = if (isSupport) {
                "✓ Customer Support Number\n\n" +
                "This number matches your configured customer support line.\n\n" +
                "When this number calls, a GREEN notification will appear."
            } else {
                "✗ Not Customer Support\n\n" +
                "This number does not match your configured customer support line.\n\n" +
                "When this number calls, a RED notification will appear."
            }
            
            AlertDialog.Builder(this)
                .setTitle("Test Result")
                .setMessage(result)
                .setPositiveButton("OK", null)
                .show()
        }
        
        builder.setNegativeButton("Cancel", null)
        builder.show()
    }
    
    private fun showPermissionDetails() {
        val permissionStatus = sdk.getPermissionStatus()
        
        AlertDialog.Builder(this)
            .setTitle("Permission Details")
            .setMessage(permissionStatus.getDetailedMessage())
            .setPositiveButton("OK", null)
            .show()
    }
    
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        
        permissionHelper.onPermissionResult(
            requestCode,
            permissions,
            grantResults,
            onGranted = {
                Toast.makeText(
                    this,
                    "✓ Permissions granted! Call detection is now active.",
                    Toast.LENGTH_LONG
                ).show()
                updateStatus()
            },
            onDenied = { deniedPermissions ->
                val message = "Some permissions were denied:\n" +
                    deniedPermissions.joinToString("\n") { "• ${it.substringAfterLast('.')}" }
                
                AlertDialog.Builder(this)
                    .setTitle("Permissions Needed")
                    .setMessage(message)
                    .setPositiveButton("Retry") { _, _ ->
                        permissionHelper.requestPermissions()
                    }
                    .setNegativeButton("Cancel", null)
                    .show()
                
                updateStatus()
            }
        )
    }
    
    override fun onResume() {
        super.onResume()
        updateStatus()
    }
}
