package com.netflux.app

import android.app.UiModeManager
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "netflux/tv",
        ).setMethodCallHandler { call, result ->
            if (call.method == "isTelevision") {
                val uiModeManager =
                    getSystemService(Context.UI_MODE_SERVICE) as UiModeManager
                result.success(
                    uiModeManager.currentModeType ==
                        Configuration.UI_MODE_TYPE_TELEVISION,
                )
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "netflux/media_source",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "takePersistablePermission" -> {
                    val uriStr = call.argument<String>("uri")
                    if (uriStr == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        val uri = Uri.parse(uriStr)
                        contentResolver.takePersistableUriPermission(
                            uri,
                            Intent.FLAG_GRANT_READ_URI_PERMISSION,
                        )
                        result.success(true)
                    } catch (_: Throwable) {
                        result.success(false)
                    }
                }
                "releasePersistablePermission" -> {
                    val uriStr = call.argument<String>("uri")
                    if (uriStr != null) {
                        try {
                            contentResolver.releasePersistableUriPermission(
                                Uri.parse(uriStr),
                                Intent.FLAG_GRANT_READ_URI_PERMISSION,
                            )
                        } catch (_: Throwable) {
                        }
                    }
                    result.success(null)
                }
                "hasPersistedPermission" -> {
                    val uriStr = call.argument<String>("uri")
                    if (uriStr == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val target = Uri.parse(uriStr)
                    val granted = contentResolver.persistedUriPermissions.any {
                        it.uri == target && it.isReadPermission
                    }
                    result.success(granted)
                }
                "documentExists" -> {
                    val uriStr = call.argument<String>("uri")
                    if (uriStr == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    ioExecutor.execute {
                        val exists = checkDocumentExists(Uri.parse(uriStr))
                        mainHandler.post { result.success(exists) }
                    }
                }
                "listTreeFiles" -> {
                    val treeUriStr = call.argument<String>("uri")
                    if (treeUriStr == null) {
                        result.success(emptyList<Map<String, Any?>>())
                        return@setMethodCallHandler
                    }
                    ioExecutor.execute {
                        try {
                            val treeUri = Uri.parse(treeUriStr)
                            val rootDocId = DocumentsContract.getTreeDocumentId(treeUri)
                            val collected = ArrayList<Map<String, Any?>>()
                            walkTree(treeUri, rootDocId, "", collected)
                            mainHandler.post { result.success(collected) }
                        } catch (t: Throwable) {
                            mainHandler.post {
                                result.error(
                                    "SCAN_ERROR",
                                    t.message ?: "Could not read folder",
                                    null,
                                )
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun checkDocumentExists(uri: Uri): Boolean {
        return try {
            contentResolver.query(
                uri,
                arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID),
                null,
                null,
                null,
            )?.use { cursor ->
                cursor.moveToFirst()
            } ?: false
        } catch (_: Throwable) {
            false
        }
    }

    private fun walkTree(
        treeUri: Uri,
        parentDocId: String,
        prefix: String,
        out: MutableList<Map<String, Any?>>,
    ) {
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, parentDocId)
        val projection = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_SIZE,
            DocumentsContract.Document.COLUMN_LAST_MODIFIED,
        )
        contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
            val idIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DOCUMENT_ID)
            val nameIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
            val mimeIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_MIME_TYPE)
            val sizeIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_SIZE)
            val modIdx = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_LAST_MODIFIED)
            while (cursor.moveToNext()) {
                val docId = if (idIdx >= 0) cursor.getString(idIdx) else continue
                val name = if (nameIdx >= 0 && !cursor.isNull(nameIdx)) cursor.getString(nameIdx) else docId
                val mime = if (mimeIdx >= 0 && !cursor.isNull(mimeIdx)) cursor.getString(mimeIdx) else ""
                val relativePath = if (prefix.isEmpty()) name else "$prefix/$name"
                if (mime == DocumentsContract.Document.MIME_TYPE_DIR) {
                    walkTree(treeUri, docId, relativePath, out)
                } else {
                    val docUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, docId)
                    val sizeBytes = if (sizeIdx >= 0 && !cursor.isNull(sizeIdx)) cursor.getLong(sizeIdx) else 0L
                    val modifiedMs = if (modIdx >= 0 && !cursor.isNull(modIdx)) cursor.getLong(modIdx) else null
                    out.add(
                        mapOf(
                            "uri" to docUri.toString(),
                            "name" to name,
                            "relativePath" to relativePath,
                            "sizeBytes" to sizeBytes,
                            "modifiedMs" to modifiedMs,
                            "mimeType" to mime,
                        ),
                    )
                }
            }
        }
    }
}
