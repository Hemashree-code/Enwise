package com.example.enwise

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import java.io.File
import java.io.FileOutputStream
import java.io.OutputStream

object FileHelper {
    fun saveFileToDownloads(context: Context, fileName: String, bytes: ByteArray): String? {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // Android 10+ (API 29+): Use MediaStore
                val contentValues = ContentValues().apply {
                    put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                    put(MediaStore.Downloads.MIME_TYPE, getMimeType(fileName))
                    put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/Enwise")
                }
                
                val resolver = context.contentResolver
                val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, contentValues)
                
                if (uri != null) {
                    resolver.openOutputStream(uri)?.use { outputStream ->
                        outputStream.write(bytes)
                    }
                    uri.toString()
                } else {
                    null
                }
            } else {
                // Android 9 and below: Direct file access
                val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
                val enwiseDir = File(downloadsDir, "Enwise")
                if (!enwiseDir.exists()) {
                    enwiseDir.mkdirs()
                }
                
                val file = File(enwiseDir, fileName)
                FileOutputStream(file).use { outputStream ->
                    outputStream.write(bytes)
                }
                file.absolutePath
            }
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }
    
    fun openFile(context: Context, filePath: String, mimeType: String?): Boolean {
        return try {
            val intent = Intent(Intent.ACTION_VIEW)
            
            if (filePath.startsWith("content://")) {
                // Content URI from MediaStore
                val uri = Uri.parse(filePath)
                intent.setDataAndType(uri, mimeType ?: getMimeTypeFromPath(filePath))
                intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            } else {
                // File path
                val file = File(filePath)
                if (!file.exists()) {
                    return false
                }
                
                val uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    // Use FileProvider for Android 7+
                    FileProvider.getUriForFile(
                        context,
                        "${context.packageName}.fileprovider",
                        file
                    )
                } else {
                    Uri.fromFile(file)
                }
                
                intent.setDataAndType(uri, mimeType ?: getMimeTypeFromPath(filePath))
                intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
    
    private fun getMimeType(fileName: String): String {
        return when {
            fileName.endsWith(".pdf", ignoreCase = true) -> "application/pdf"
            fileName.endsWith(".csv", ignoreCase = true) -> "text/csv"
            fileName.endsWith(".gz", ignoreCase = true) -> "application/gzip"
            fileName.endsWith(".csv.gz", ignoreCase = true) -> "application/gzip"
            else -> "application/octet-stream"
        }
    }
    
    private fun getMimeTypeFromPath(path: String): String {
        val fileName = if (path.contains("/")) {
            path.substring(path.lastIndexOf("/") + 1)
        } else {
            path
        }
        return getMimeType(fileName)
    }
}

