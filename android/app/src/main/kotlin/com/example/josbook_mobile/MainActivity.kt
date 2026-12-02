package com.example.josbook_mobile

import android.Manifest
import android.content.ContentValues
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

private const val DOWNLOADS_CHANNEL = "josbook_mobile/downloads"
private const val WRITE_STORAGE_REQUEST = 701

private data class PendingPdfDownload(
    val fileName: String,
    val bytes: ByteArray,
    val result: MethodChannel.Result,
)

class MainActivity : FlutterActivity() {
    private var pendingPdfDownload: PendingPdfDownload? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DOWNLOADS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "savePdf") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val fileName = call.argument<String>("fileName")
            val bytes = call.argument<ByteArray>("bytes")
            if (fileName.isNullOrBlank() || File(fileName).name != fileName || bytes == null) {
                result.error("invalid_file", "Data PDF tidak valid.", null)
                return@setMethodCallHandler
            }

            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                if (pendingPdfDownload != null) {
                    result.error("download_busy", "Unduhan lain sedang diproses.", null)
                    return@setMethodCallHandler
                }
                pendingPdfDownload = PendingPdfDownload(fileName, bytes, result)
                requestPermissions(
                    arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                    WRITE_STORAGE_REQUEST,
                )
                return@setMethodCallHandler
            }

            savePdf(fileName, bytes, result)
        }
    }

    @Deprecated("Deprecated in Android")
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != WRITE_STORAGE_REQUEST) return

        val pending = pendingPdfDownload ?: return
        pendingPdfDownload = null
        if (grantResults.firstOrNull() != PackageManager.PERMISSION_GRANTED) {
            pending.result.error(
                "permission_denied",
                "Izin penyimpanan diperlukan untuk menyimpan PDF.",
                null,
            )
            return
        }
        savePdf(pending.fileName, pending.bytes, pending.result)
    }

    private fun savePdf(
        fileName: String,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                savePdfWithMediaStore(fileName, bytes)
            } else {
                savePdfToLegacyDownloads(fileName, bytes)
            }
            result.success(null)
        } catch (error: Exception) {
            result.error("save_failed", "PDF gagal disimpan.", error.message)
        }
    }

    private fun savePdfWithMediaStore(fileName: String, bytes: ByteArray) {
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, "application/pdf")
            put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: error("Tidak dapat membuat file PDF di Unduhan.")

        try {
            val output = contentResolver.openOutputStream(uri)
                ?: error("Tidak dapat membuka file PDF untuk ditulis.")
            output.use { it.write(bytes) }
            val published = ContentValues().apply {
                put(MediaStore.MediaColumns.IS_PENDING, 0)
            }
            contentResolver.update(uri, published, null, null)
        } catch (error: Exception) {
            contentResolver.delete(uri, null, null)
            throw error
        }
    }

    private fun savePdfToLegacyDownloads(fileName: String, bytes: ByteArray) {
        val directory = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS,
        )
        if (!directory.exists() && !directory.mkdirs()) {
            error("Tidak dapat membuat folder Unduhan.")
        }
        val file = File(directory, fileName)
        file.writeBytes(bytes)
        MediaScannerConnection.scanFile(
            this,
            arrayOf(file.absolutePath),
            arrayOf("application/pdf"),
            null,
        )
    }
}
