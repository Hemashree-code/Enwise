package com.example.enwise

import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterFragmentActivity() {
    private val CHANNEL = "com.example.enwise/file_helper"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveFileToDownloads" -> {
                    val fileName = call.argument<String>("fileName")
                    val bytes = call.argument<ByteArray>("bytes")
                    
                    if (fileName != null && bytes != null) {
                        val filePath = FileHelper.saveFileToDownloads(this, fileName, bytes)
                        if (filePath != null) {
                            result.success(filePath)
                        } else {
                            result.error("SAVE_ERROR", "Failed to save file", null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "FileName or bytes is null", null)
                    }
                }
                "openFile" -> {
                    val filePath = call.argument<String>("filePath")
                    val mimeType = call.argument<String>("mimeType")
                    
                    if (filePath != null) {
                        val success = FileHelper.openFile(this, filePath, mimeType)
                        if (success) {
                            result.success(true)
                        } else {
                            result.error("OPEN_ERROR", "Failed to open file", null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "FilePath is null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
