package com.example.josbook_mobile

import android.Manifest
import android.content.ContentValues
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.widget.Toast
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

private const val DOWNLOADS_CHANNEL = "josbook_mobile/downloads"
private const val WRITE_STORAGE_REQUEST = 701
private const val POST_NOTIFICATIONS_REQUEST = 702
private const val PDF_NOTIFICATION_CHANNEL = "pdf_downloads"

private data class PendingPdfDownload(
    val fileName: String,
    val bytes: ByteArray,
    val result: MethodChannel.Result,
)

private data class PendingPdfNotification(
    val fileName: String,
    val uri: Uri,
    val result: MethodChannel.Result,
)

class MainActivity : FlutterActivity() {
    private var pendingPdfDownload: PendingPdfDownload? = null
    private val pendingPdfNotifications = mutableListOf<PendingPdfNotification>()
    private var requestingNotificationPermission = false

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
        if (requestCode == POST_NOTIFICATIONS_REQUEST) {
            requestingNotificationPermission = false
            val permissionGranted =
                grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
            val pending = pendingPdfNotifications.toList()
            pendingPdfNotifications.clear()
            pending.forEach { completePdfNotification(it, permissionGranted) }
            return
        }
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
        val uri = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                savePdfWithMediaStore(fileName, bytes)
            } else {
                savePdfToLegacyDownloads(fileName, bytes)
            }
        } catch (error: Exception) {
            result.error("save_failed", "PDF gagal disimpan.", error.message)
            return
        }

        notifyWhenAllowed(PendingPdfNotification(fileName, uri, result))
    }

    private fun savePdfWithMediaStore(fileName: String, bytes: ByteArray): Uri {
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
            if (contentResolver.update(uri, published, null, null) != 1) {
                error("Tidak dapat menyelesaikan penyimpanan PDF.")
            }
        } catch (error: Exception) {
            contentResolver.delete(uri, null, null)
            throw error
        }
        return uri
    }

    private fun savePdfToLegacyDownloads(fileName: String, bytes: ByteArray): Uri {
        val directory = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS,
        )
        if (!directory.exists() && !directory.mkdirs()) {
            error("Tidak dapat membuat folder Unduhan.")
        }
        val file = File(directory, fileName)
        file.writeBytes(bytes)
        if (!file.isFile || file.length() != bytes.size.toLong()) {
            error("PDF tidak tersimpan dengan lengkap.")
        }
        MediaScannerConnection.scanFile(
            this,
            arrayOf(file.absolutePath),
            arrayOf("application/pdf"),
            null,
        )
        return FileProvider.getUriForFile(
            this,
            "$packageName.fileprovider",
            file,
        )
    }

    private fun notifyWhenAllowed(pending: PendingPdfNotification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            pendingPdfNotifications.add(pending)
            if (!requestingNotificationPermission) {
                requestingNotificationPermission = true
                requestPermissions(
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    POST_NOTIFICATIONS_REQUEST,
                )
            }
            return
        }
        completePdfNotification(pending, permissionGranted = true)
    }

    private fun completePdfNotification(
        pending: PendingPdfNotification,
        permissionGranted: Boolean,
    ) {
        if (!permissionGranted) {
            Toast.makeText(
                this,
                "PDF tersimpan, tetapi izin notifikasi tidak diberikan.",
                Toast.LENGTH_LONG,
            ).show()
            pending.result.success(null)
            return
        }

        try {
            showPdfNotification(pending.fileName, pending.uri)
        } catch (error: Exception) {
            Toast.makeText(
                this,
                "PDF tersimpan, tetapi notifikasi gagal ditampilkan.",
                Toast.LENGTH_LONG,
            ).show()
        }
        pending.result.success(null)
    }

    private fun showPdfNotification(fileName: String, uri: Uri) {
        val notificationManager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                PDF_NOTIFICATION_CHANNEL,
                "Unduhan PDF",
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply {
                description = "Status unduhan PDF JosBook"
            }
            notificationManager.createNotificationChannel(channel)
        }

        if ((Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                !notificationManager.areNotificationsEnabled()) ||
            (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                notificationManager.getNotificationChannel(PDF_NOTIFICATION_CHANNEL)
                    ?.importance == NotificationManager.IMPORTANCE_NONE)
        ) {
            Toast.makeText(
                this,
                "PDF tersimpan, tetapi notifikasi unduhan dinonaktifkan.",
                Toast.LENGTH_LONG,
            ).show()
            return
        }

        val viewIntent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, "application/pdf")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            clipData = ClipData.newUri(contentResolver, fileName, uri)
        }
        val chooserIntent = Intent.createChooser(viewIntent, "Buka PDF dengan").apply {
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        val notificationId = uri.hashCode()
        val openPdfIntent = PendingIntent.getActivity(
            this,
            notificationId,
            chooserIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, PDF_NOTIFICATION_CHANNEL)
        } else {
            Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(R.drawable.ic_download_done)
            .setContentTitle("Download selesai")
            .setContentText(fileName)
            .setStyle(
                Notification.BigTextStyle().bigText(
                    "$fileName berhasil diunduh. Ketuk untuk memilih aplikasi pembuka.",
                ),
            )
            .setCategory(Notification.CATEGORY_STATUS)
            .setAutoCancel(true)
            .setContentIntent(openPdfIntent)
            .setPriority(Notification.PRIORITY_DEFAULT)
            .build()

        notificationManager.notify(notificationId, notification)
    }
}
