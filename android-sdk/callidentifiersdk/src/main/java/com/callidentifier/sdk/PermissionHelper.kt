package com.callidentifier.sdk

import android.app.Activity
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat

/**
 * Helper class for requesting runtime permissions
 * Simplifies permission handling for integrators
 */
class PermissionHelper(private val activity: Activity) {
    
    companion object {
        /**
         * Default request code for permissions
         */
        const val PERMISSION_REQUEST_CODE = 1001
    }
    
    private val sdk = CallIdentifierSDK.getInstance()
    
    /**
     * Request all required runtime permissions
     * @param requestCode Optional custom request code (default: 1001)
     */
    fun requestPermissions(requestCode: Int = PERMISSION_REQUEST_CODE) {
        val permissions = sdk.getRequiredPermissions()
        
        if (!sdk.hasRequiredPermissions()) {
            ActivityCompat.requestPermissions(
                activity,
                permissions,
                requestCode
            )
        }
    }
    
    /**
     * Check if all permissions are granted
     * @return true if all required permissions are granted
     */
    fun arePermissionsGranted(): Boolean {
        return sdk.hasRequiredPermissions()
    }
    
    /**
     * Handle permission request result
     * Call this from your Activity's onRequestPermissionsResult
     * 
     * @param requestCode The request code passed to requestPermissions
     * @param permissions The requested permissions
     * @param grantResults The grant results for the permissions
     * @param onGranted Callback when all permissions are granted
     * @param onDenied Callback with list of denied permissions
     */
    fun onPermissionResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
        onGranted: () -> Unit,
        onDenied: (List<String>) -> Unit
    ) {
        if (requestCode == PERMISSION_REQUEST_CODE) {
            val deniedPermissions = mutableListOf<String>()
            
            permissions.forEachIndexed { index, permission ->
                if (grantResults.getOrNull(index) != PackageManager.PERMISSION_GRANTED) {
                    deniedPermissions.add(permission)
                }
            }
            
            if (deniedPermissions.isEmpty()) {
                onGranted()
            } else {
                onDenied(deniedPermissions)
            }
        }
    }
    
    /**
     * Check if we should show rationale for a specific permission
     * @param permission The permission to check
     * @return true if rationale should be shown
     */
    fun shouldShowRationale(permission: String): Boolean {
        return ActivityCompat.shouldShowRequestPermissionRationale(activity, permission)
    }
    
    /**
     * Get permission status with details
     * @return PermissionStatus object with detailed information
     */
    fun getPermissionStatus(): PermissionStatus {
        return sdk.getPermissionStatus()
    }
}
