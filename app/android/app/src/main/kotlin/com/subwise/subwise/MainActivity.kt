package com.subwise.subwise

import android.app.Activity
import android.content.ContentValues
import android.content.Intent
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val FILE_EXPORT_CHANNEL = "com.subwise.subwise/file_export"
        private const val REQUEST_CREATE_CSV = 9412
    }

    private var pendingCreateResult: MethodChannel.Result? = null
    private var pendingCsvBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            FILE_EXPORT_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveCsvToDownloads" -> {
                    val fileName = call.argument<String>("fileName") ?: "subwise_export.csv"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null) {
                        result.error("INVALID_ARGS", "CSV bytes are required", null)
                        return@setMethodCallHandler
                    }
                    handleSaveCsvToDownloads(fileName, bytes, result)
                }
                "openExternalUrl" -> {
                    val rawUrl = call.argument<String>("url")?.trim()
                    if (rawUrl.isNullOrEmpty() ||
                        (!rawUrl.startsWith("https://") && !rawUrl.startsWith("http://"))
                    ) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(Intent.ACTION_VIEW, android.net.Uri.parse(rawUrl)).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun handleSaveCsvToDownloads(
        fileName: String,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                val relativePath = "${Environment.DIRECTORY_DOWNLOADS}/SubWise"
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                    put(MediaStore.MediaColumns.MIME_TYPE, "text/csv")
                    put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                    put(MediaStore.MediaColumns.IS_PENDING, 1)
                }

                val resolver = applicationContext.contentResolver
                val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                    ?: run {
                        result.error("MEDIASTORE_ERROR", "Failed to create download entry", null)
                        return
                    }

                try {
                    resolver.openOutputStream(uri)?.use { stream ->
                        stream.write(bytes)
                        stream.flush()
                    } ?: throw IllegalStateException("Unable to open output stream")

                    val completeValues = ContentValues().apply {
                        put(MediaStore.MediaColumns.IS_PENDING, 0)
                    }
                    resolver.update(uri, completeValues, null, null)
                } catch (e: Exception) {
                    resolver.delete(uri, null, null)
                    result.error("WRITE_ERROR", e.message, null)
                    return
                }

                val savedName = queryDisplayName(uri) ?: fileName
                result.success("Download/SubWise/$savedName")
            } catch (e: Exception) {
                result.error("SAVE_ERROR", e.message, null)
            }
            return
        }

        // Android 7.0 - 9 (API 24-28): use Storage Access Framework Save As dialog
        // so no broad storage permission is ever required.
        if (pendingCreateResult != null) {
            result.error("BUSY", "Another save dialog is already open", null)
            return
        }
        pendingCreateResult = result
        pendingCsvBytes = bytes
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "text/csv"
            putExtra(Intent.EXTRA_TITLE, fileName)
        }
        @Suppress("DEPRECATION")
        startActivityForResult(intent, REQUEST_CREATE_CSV)
    }

    @Deprecated("Deprecated in Android Activity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_CREATE_CSV) {
            val callback = pendingCreateResult
            val bytes = pendingCsvBytes
            pendingCreateResult = null
            pendingCsvBytes = null

            if (callback == null) return
            if (resultCode != Activity.RESULT_OK || data?.data == null || bytes == null) {
                callback.success(null)
                return
            }

            val uri = data.data!!
            try {
                contentResolver.openOutputStream(uri)?.use { stream ->
                    stream.write(bytes)
                    stream.flush()
                } ?: throw IllegalStateException("Unable to open destination stream")
                val savedName = queryDisplayName(uri) ?: "subwise_export.csv"
                callback.success(savedName)
            } catch (e: Exception) {
                callback.error("SAF_WRITE_ERROR", e.message, null)
            }
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun queryDisplayName(uri: android.net.Uri): String? {
        return try {
            contentResolver.query(
                uri,
                arrayOf(OpenableColumns.DISPLAY_NAME),
                null,
                null,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (idx >= 0) cursor.getString(idx) else null
                } else {
                    null
                }
            }
        } catch (_: Exception) {
            null
        }
    }
}
