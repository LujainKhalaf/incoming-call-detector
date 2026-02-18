package com.callidentifier.sdk

/**
 * Represents the status of permissions
 */
data class PermissionStatus(
    /**
     * Whether all required permissions are granted
     */
    val allGranted: Boolean,
    
    /**
     * List of permissions that are granted
     */
    val grantedPermissions: List<String>,
    
    /**
     * List of permissions that are denied
     */
    val deniedPermissions: List<String>,
    
    /**
     * List of all required permissions
     */
    val requiredPermissions: List<String>
) {
    /**
     * Get a human-readable status message
     */
    fun getStatusMessage(): String {
        return when {
            allGranted -> "✓ All permissions granted"
            deniedPermissions.isEmpty() -> "⚠ No permissions granted"
            else -> "⚠ ${deniedPermissions.size} permission(s) needed"
        }
    }
    
    /**
     * Get detailed description of permission status
     */
    fun getDetailedMessage(): String {
        return buildString {
            appendLine("Permission Status:")
            appendLine()
            appendLine("Granted (${grantedPermissions.size}):")
            grantedPermissions.forEach { appendLine("  ✓ ${getPermissionName(it)}") }
            
            if (deniedPermissions.isNotEmpty()) {
                appendLine()
                appendLine("Denied (${deniedPermissions.size}):")
                deniedPermissions.forEach { appendLine("  ✗ ${getPermissionName(it)}") }
            }
        }
    }
    
    private fun getPermissionName(permission: String): String {
        return permission.substringAfterLast('.')
    }
}
