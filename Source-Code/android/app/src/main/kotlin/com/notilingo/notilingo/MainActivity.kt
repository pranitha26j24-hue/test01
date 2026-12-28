package com.notilingo.notilingo

import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import android.speech.RecognizerIntent
import android.speech.tts.TextToSpeech
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.Locale
import java.util.UUID

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val dbChannelName = "com.notilingo.notilingo/db"
    private val voiceChannelName = "com.notilingo.notilingo/voice"
    private val filesChannelName = "com.notilingo.notilingo/files"
    private val notifyChannelName = "com.notilingo.notilingo/notifications"
    private val notifChannelId = "notilingo_community_alerts"

    private val reqSpeechInput = 4001
    private val reqOpenDoc = 4002
    private val reqPostNotif = 4003

    private lateinit var dbHelper: NotilingoDbHelper
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingSpeechResult: MethodChannel.Result? = null
    private var pendingFileResult: MethodChannel.Result? = null
    private var nextNotifId = 100

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        dbHelper = NotilingoDbHelper(applicationContext)
        tts = TextToSpeech(applicationContext, this)
        ensureNotificationChannel()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, dbChannelName)
            .setMethodCallHandler { call, result -> handleDbCall(call, result) }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, voiceChannelName)
            .setMethodCallHandler { call, result -> handleVoiceCall(call, result) }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, filesChannelName)
            .setMethodCallHandler { call, result -> handleFilesCall(call, result) }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, notifyChannelName)
            .setMethodCallHandler { call, result -> handleNotifyCall(call, result) }
    }

    override fun onInit(status: Int) {
        ttsReady = status == TextToSpeech.SUCCESS
    }

    override fun onDestroy() {
        tts?.stop()
        tts?.shutdown()
        dbHelper.close()
        super.onDestroy()
    }

    private fun handleDbCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            val db = dbHelper.writableDatabase
            when (call.method) {
                "init" -> result.success(true)
                "execute" -> {
                    val sql = call.argument<String>("sql") ?: return result.error("ARG", "Missing sql", null)
                    val args = call.argument<List<Any?>>("args")
                    if (args.isNullOrEmpty()) {
                        db.execSQL(sql)
                    } else {
                        db.execSQL(sql, args.toTypedArray())
                    }
                    result.success(true)
                }
                "query" -> {
                    val sql = call.argument<String>("sql") ?: return result.error("ARG", "Missing sql", null)
                    val args = call.argument<List<Any?>>("args")?.map { it?.toString() }?.toTypedArray()
                    val rows = mutableListOf<Map<String, Any?>>()
                    db.rawQuery(sql, args).use { cursor ->
                        val colCount = cursor.columnCount
                        while (cursor.moveToNext()) {
                            val row = LinkedHashMap<String, Any?>()
                            for (i in 0 until colCount) {
                                val name = cursor.getColumnName(i)
                                row[name] = when (cursor.getType(i)) {
                                    android.database.Cursor.FIELD_TYPE_NULL -> null
                                    android.database.Cursor.FIELD_TYPE_INTEGER -> cursor.getLong(i)
                                    android.database.Cursor.FIELD_TYPE_FLOAT -> cursor.getDouble(i)
                                    android.database.Cursor.FIELD_TYPE_STRING -> cursor.getString(i)
                                    android.database.Cursor.FIELD_TYPE_BLOB -> cursor.getBlob(i)
                                    else -> cursor.getString(i)
                                }
                            }
                            rows.add(row)
                        }
                    }
                    result.success(rows)
                }
                "insert" -> {
                    val table = call.argument<String>("table") ?: return result.error("ARG", "Missing table", null)
                    val valuesMap = call.argument<Map<String, Any?>>("values") ?: emptyMap()
                    val cv = toContentValues(valuesMap)
                    val id = db.insertWithOnConflict(table, null, cv, SQLiteDatabase.CONFLICT_REPLACE)
                    result.success(id)
                }
                "update" -> {
                    val table = call.argument<String>("table") ?: return result.error("ARG", "Missing table", null)
                    val valuesMap = call.argument<Map<String, Any?>>("values") ?: emptyMap()
                    val whereClause = call.argument<String>("where")
                    val whereArgs = call.argument<List<Any?>>("whereArgs")?.map { it?.toString() }?.toTypedArray()
                    val cv = toContentValues(valuesMap)
                    val count = db.update(table, cv, whereClause, whereArgs)
                    result.success(count)
                }
                "delete" -> {
                    val table = call.argument<String>("table") ?: return result.error("ARG", "Missing table", null)
                    val whereClause = call.argument<String>("where")
                    val whereArgs = call.argument<List<Any?>>("whereArgs")?.map { it?.toString() }?.toTypedArray()
                    val count = db.delete(table, whereClause, whereArgs)
                    result.success(count)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("DB_ERROR", e.message, null)
        }
    }

    private fun toContentValues(map: Map<String, Any?>): ContentValues {
        val cv = ContentValues()
        for ((k, v) in map) {
            when (v) {
                null -> cv.putNull(k)
                is Int -> cv.put(k, v)
                is Long -> cv.put(k, v)
                is Double -> cv.put(k, v)
                is Float -> cv.put(k, v)
                is Boolean -> cv.put(k, if (v) 1 else 0)
                is ByteArray -> cv.put(k, v)
                else -> cv.put(k, v.toString())
            }
        }
        return cv
    }

    private fun handleVoiceCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "speak" -> {
                val text = call.argument<String>("text") ?: ""
                val langTag = call.argument<String>("language") ?: "en-IN"
                val engine = tts
                if (!ttsReady || engine == null) {
                    result.success(mapOf("ok" to false, "message" to "Text-to-speech engine is not ready on this device."))
                    return
                }
                try {
                    val locale = Locale.forLanguageTag(langTag)
                    val langResult = engine.setLanguage(locale)
                    if (langResult == TextToSpeech.LANG_MISSING_DATA || langResult == TextToSpeech.LANG_NOT_SUPPORTED) {
                        engine.setLanguage(Locale.forLanguageTag("en-IN"))
                        engine.setSpeechRate(0.95f)
                        engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, UUID.randomUUID().toString())
                        result.success(
                            mapOf(
                                "ok" to true,
                                "fallback" to true,
                                "message" to "Voice pack for $langTag not installed; reading using default voice."
                            )
                        )
                    } else {
                        engine.setSpeechRate(0.95f)
                        engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, UUID.randomUUID().toString())
                        result.success(mapOf("ok" to true, "fallback" to false, "message" to "Speaking in $langTag"))
                    }
                } catch (e: Exception) {
                    result.success(mapOf("ok" to false, "message" to (e.message ?: "Unable to speak text.")))
                }
            }
            "stop" -> {
                tts?.stop()
                result.success(true)
            }
            "listen" -> {
                val langTag = call.argument<String>("language") ?: "en-IN"
                if (pendingSpeechResult != null) {
                    result.error("BUSY", "Speech recognition already in progress", null)
                    return
                }
                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE, langTag)
                    putExtra(RecognizerIntent.EXTRA_PROMPT, "Speak notice or question for Notilingo")
                }
                try {
                    pendingSpeechResult = result
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, reqSpeechInput)
                } catch (e: Exception) {
                    pendingSpeechResult = null
                    result.success(mapOf("ok" to false, "text" to "", "message" to "Speech recognition service unavailable on this device."))
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun handleFilesCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickFile" -> {
                val type = call.argument<String>("type") ?: "any"
                if (pendingFileResult != null) {
                    result.error("BUSY", "File picker already open", null)
                    return
                }
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    when (type) {
                        "image" -> this.type = "image/*"
                        "pdf" -> this.type = "application/pdf"
                        else -> {
                            this.type = "*/*"
                            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/*", "application/pdf"))
                        }
                    }
                }
                try {
                    pendingFileResult = result
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, reqOpenDoc)
                } catch (e: Exception) {
                    pendingFileResult = null
                    result.error("PICKER_ERROR", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun handleNotifyCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "show" -> {
                val title = call.argument<String>("title") ?: "Notilingo"
                val body = call.argument<String>("body") ?: ""
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    if (ContextCompat.checkSelfPermission(this, android.Manifest.permission.POST_NOTIFICATIONS)
                        != PackageManager.PERMISSION_GRANTED
                    ) {
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),
                            reqPostNotif
                        )
                        result.success(false)
                        return
                    }
                }
                val builder = NotificationCompat.Builder(this, notifChannelId)
                    .setSmallIcon(R.mipmap.ic_launcher)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                    .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                    .setAutoCancel(true)
                NotificationManagerCompat.from(this).notify(nextNotifId++, builder.build())
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                notifChannelId,
                "Notilingo Community Alerts",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Community notices, class confirmations, and schedule updates."
            }
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(channel)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == reqSpeechInput) {
            val cb = pendingSpeechResult
            pendingSpeechResult = null
            if (cb != null) {
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val matches = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
                    val text = matches?.firstOrNull() ?: ""
                    cb.success(mapOf("ok" to text.isNotEmpty(), "text" to text, "message" to "Captured"))
                } else {
                    cb.success(mapOf("ok" to false, "text" to "", "message" to "Voice input cancelled"))
                }
            }
        } else if (requestCode == reqOpenDoc) {
            val cb = pendingFileResult
            pendingFileResult = null
            if (cb != null) {
                val uri = data?.data
                if (resultCode == Activity.RESULT_OK && uri != null) {
                    val info = copyUriToInternalStorage(uri)
                    cb.success(info)
                } else {
                    cb.success(null)
                }
            }
        }
    }

    private fun copyUriToInternalStorage(uri: Uri): Map<String, Any?>? {
        return try {
            val cr = applicationContext.contentResolver
            val mime = cr.getType(uri) ?: "application/octet-stream"
            var displayName = "attachment_${System.currentTimeMillis()}"
            var sizeBytes = 0L
            cr.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null)?.use { c ->
                if (c.moveToFirst()) {
                    val nameIdx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    val sizeIdx = c.getColumnIndex(OpenableColumns.SIZE)
                    if (nameIdx >= 0 && !c.isNull(nameIdx)) displayName = c.getString(nameIdx)
                    if (sizeIdx >= 0 && !c.isNull(sizeIdx)) sizeBytes = c.getLong(sizeIdx)
                }
            }
            val safeName = displayName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
            val uploadsDir = File(filesDir, "uploads")
            if (!uploadsDir.exists()) uploadsDir.mkdirs()
            val outFile = File(uploadsDir, "${System.currentTimeMillis()}_$safeName")
            cr.openInputStream(uri)?.use { input ->
                FileOutputStream(outFile).use { output ->
                    input.copyTo(output)
                }
            }
            mapOf(
                "name" to displayName,
                "path" to outFile.absolutePath,
                "mime" to mime,
                "size" to (if (sizeBytes > 0L) sizeBytes else outFile.length())
            )
        } catch (e: Exception) {
            null
        }
    }
}

class NotilingoDbHelper(context: Context) : SQLiteOpenHelper(context, "notilingo.db", null, 1) {
    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS users (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                email TEXT NOT NULL UNIQUE,
                phone TEXT NOT NULL,
                password_hash TEXT NOT NULL,
                password_salt TEXT NOT NULL,
                preferred_language TEXT NOT NULL,
                role TEXT NOT NULL,
                created_at TEXT NOT NULL
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS notices (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                category TEXT NOT NULL,
                source_language TEXT NOT NULL,
                location TEXT NOT NULL,
                author_name TEXT NOT NULL,
                created_at TEXT NOT NULL,
                is_urgent INTEGER NOT NULL DEFAULT 0,
                attachment_type TEXT NOT NULL DEFAULT 'text',
                attachment_name TEXT,
                attachment_path TEXT,
                attachment_size INTEGER
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS translations (
                id TEXT PRIMARY KEY,
                notice_id TEXT NOT NULL,
                language_code TEXT NOT NULL,
                translated_title TEXT NOT NULL,
                translated_body TEXT NOT NULL,
                verified_by_admin INTEGER NOT NULL DEFAULT 0,
                updated_at TEXT NOT NULL,
                UNIQUE(notice_id, language_code)
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS classes (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                description TEXT NOT NULL,
                category TEXT NOT NULL,
                instructor_name TEXT NOT NULL,
                instructor_bio TEXT NOT NULL,
                instructor_contact TEXT NOT NULL,
                location TEXT NOT NULL,
                language_code TEXT NOT NULL,
                fee REAL NOT NULL,
                schedule TEXT NOT NULL,
                start_date TEXT NOT NULL,
                total_seats INTEGER NOT NULL,
                available_seats INTEGER NOT NULL
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS registrations (
                id TEXT PRIMARY KEY,
                user_id TEXT NOT NULL,
                class_id TEXT NOT NULL,
                class_title TEXT NOT NULL,
                student_name TEXT NOT NULL,
                contact_phone TEXT NOT NULL,
                contact_email TEXT NOT NULL,
                notes TEXT,
                registration_date TEXT NOT NULL,
                status TEXT NOT NULL,
                activity_log TEXT
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS notifications (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                type TEXT NOT NULL,
                created_at TEXT NOT NULL,
                is_read INTEGER NOT NULL DEFAULT 0,
                target_id TEXT
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS discussions (
                id TEXT PRIMARY KEY,
                author_id TEXT NOT NULL,
                author_name TEXT NOT NULL,
                topic TEXT NOT NULL,
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                likes INTEGER NOT NULL DEFAULT 0,
                liked_by_me INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS discussion_replies (
                id TEXT PRIMARY KEY,
                discussion_id TEXT NOT NULL,
                author_name TEXT NOT NULL,
                body TEXT NOT NULL,
                created_at TEXT NOT NULL
            )
        """.trimIndent())
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS kv_store (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL
            )
        """.trimIndent())
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // Schema v1; add migrations here for future schema revisions.
    }
}
