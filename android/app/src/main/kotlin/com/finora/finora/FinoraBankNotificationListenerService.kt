package com.finora.finora

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.media.AudioAttributes
import android.net.Uri
import android.content.ContentValues
import android.os.Bundle
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import android.content.Context
import android.content.ComponentName
import android.content.pm.PackageManager
import java.security.MessageDigest
import java.text.Normalizer
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject

class FinoraBankNotificationListenerService : NotificationListenerService() {

    companion object {
        private const val TAG = "FinoraBankSync"
        const val PREFS_NAME = "finora_bank_sync_prefs"
        const val KEY_PENDING_NOTIFICATIONS = "pending_notifications"
        private const val KEY_HANDLED = "handled_notifications"
        private const val KEY_EXTRA_BADGE_COUNT = "extra_badge_count"
        const val CHANNEL_BANK_SYNC = "finora_bank_sync_channel_v3"
        const val CHANNEL_APP_BADGE = "finora_app_badge_channel_v2"
        const val CHANNEL_ACTIVITY = "finora_activity_channel_v2"
        private const val BADGE_NOTIFICATION_ID = 88888
        @Volatile var instance: FinoraBankNotificationListenerService? = null
        @Volatile var connected = false
        var onConnectionStatusChanged: ((Boolean) -> Unit)? = null
        private val queueLock = Any()

        fun ensureNotificationChannels(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            try {
                val notificationManager =
                    context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

                // Remove legacy channels so Android applies FINORA's custom signature chime cleanly.
                try {
                    notificationManager.deleteNotificationChannel("finora_app_badge_channel")
                    notificationManager.deleteNotificationChannel("finora_bank_sync_channel")
                    notificationManager.deleteNotificationChannel("finora_bank_sync_channel_v2")
                    notificationManager.deleteNotificationChannel("finora_activity_channel_v1")
                } catch (_: Exception) {}

                val notifAudioAttrs = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()

                val bankSoundUri = Uri.parse(
                    "android.resource://${context.packageName}/${R.raw.finora_bank_chime}"
                )
                val activitySoundUri = Uri.parse(
                    "android.resource://${context.packageName}/${R.raw.finora_budget_ping}"
                )

                val bankChannel = NotificationChannel(
                    CHANNEL_BANK_SYNC,
                    "Biến động số dư ngân hàng (Âm FINORA)",
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = "Thông báo ngay với âm chuông FINORA riêng khi nhận được biến động số dư từ ngân hàng hoặc ví điện tử"
                    setSound(bankSoundUri, notifAudioAttrs)
                    enableVibration(true)
                    vibrationPattern = longArrayOf(0L, 120L, 70L, 160L)
                    setShowBadge(false)
                }
                notificationManager.createNotificationChannel(bankChannel)

                val activityChannel = NotificationChannel(
                    CHANNEL_ACTIVITY,
                    "Nhắc nhở & Hoạt động tài chính (Âm FINORA)",
                    NotificationManager.IMPORTANCE_DEFAULT
                ).apply {
                    description = "Cảnh báo hạn mức, nhắc lịch sổ nợ và hoạt động ví gia đình"
                    setSound(activitySoundUri, notifAudioAttrs)
                    enableVibration(true)
                    setShowBadge(false)
                }
                notificationManager.createNotificationChannel(activityChannel)

                // Launcher badge channel must be IMPORTANCE_LOW+ and not MIN so launchers show badge numbers.
                val badgeChannel = NotificationChannel(
                    CHANNEL_APP_BADGE,
                    "Số thông báo trên biểu tượng ứng dụng",
                    NotificationManager.IMPORTANCE_LOW
                ).apply {
                    description = "Hiển thị số lượng biến động và thông báo chưa đọc trên icon FINORA"
                    setSound(null, null)
                    enableVibration(false)
                    setShowBadge(true)
                }
                notificationManager.createNotificationChannel(badgeChannel)
            } catch (e: Exception) {
                Log.w(TAG, "Failed to create notification channels: ${e.message}")
            }
        }

        fun setExtraBadgeCount(context: Context, extraCount: Int) {
            val sanitized = extraCount.coerceAtLeast(0)
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().putInt(KEY_EXTRA_BADGE_COUNT, sanitized).apply()
            refreshCombinedBadge(context)
        }

        fun refreshCombinedBadge(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val pendingCount = try {
                JSONArray(prefs.getString(KEY_PENDING_NOTIFICATIONS, "[]")).length()
            } catch (_: Exception) {
                0
            }
            val extraCount = prefs.getInt(KEY_EXTRA_BADGE_COUNT, 0).coerceAtLeast(0)
            updateAppBadge(context, pendingCount + extraCount)
        }

        fun updateAppBadge(context: Context, rawCount: Int) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val badgeEnabled = prefs.getBoolean("finora_notify_app_badge", true)
            val count = if (badgeEnabled) rawCount.coerceAtLeast(0) else 0
            try {
                ensureNotificationChannels(context)
                val notificationManager =
                    context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

                if (count > 0 && NotificationManagerCompat.from(context).areNotificationsEnabled()) {
                    val launchIntent = Intent(context, MainActivity::class.java).apply {
                        action = Intent.ACTION_MAIN
                        addCategory(Intent.CATEGORY_LAUNCHER)
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP
                        putExtra("from_bank_sync", true)
                    }
                    val pendingIntent = PendingIntent.getActivity(
                        context,
                        8888,
                        launchIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or
                            (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
                    )

                    val pendingLen = try {
                        val p = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        JSONArray(p.getString(KEY_PENDING_NOTIFICATIONS, "[]")).length()
                    } catch (_: Exception) {
                        0
                    }
                    val summaryText = if (pendingLen > 0) {
                        "Có $count thông báo ($pendingLen biến động số dư chờ ghi sổ)"
                    } else {
                        "Có $count thông báo chưa đọc trong FINORA"
                    }

                    val builder = NotificationCompat.Builder(context, CHANNEL_APP_BADGE)
                        .setSmallIcon(R.drawable.finora_bank_notification)
                        .setContentTitle("FINORA")
                        .setContentText(summaryText)
                        .setNumber(count)
                        .setBadgeIconType(NotificationCompat.BADGE_ICON_SMALL)
                        .setPriority(NotificationCompat.PRIORITY_LOW)
                        .setCategory(NotificationCompat.CATEGORY_STATUS)
                        .setGroup("finora_app_badge_group")
                        .setOnlyAlertOnce(true)
                        .setSilent(true)
                        .setOngoing(false)
                        .setAutoCancel(false)
                        .setContentIntent(pendingIntent)

                    val notification = builder.build()
                    // Reflection fallback for MIUI / HyperOS badge field
                    try {
                        val field = notification.javaClass.getDeclaredField("extraNotification")
                        val extraNotification = field.get(notification)
                        val setMsgCount = extraNotification?.javaClass?.getDeclaredMethod(
                            "setMessageCount",
                            Int::class.javaPrimitiveType
                        )
                        setMsgCount?.invoke(extraNotification, count)
                    } catch (_: Exception) {}

                    notificationManager.notify(BADGE_NOTIFICATION_ID, notification)
                } else {
                    notificationManager.cancel(BADGE_NOTIFICATION_ID)
                }

                val launcherClass = context.packageManager
                    .getLaunchIntentForPackage(context.packageName)
                    ?.component
                    ?.className
                    ?: "com.finora.finora.MainActivity"

                // 1. Samsung OneUI Badge (update first, insert fallback)
                try {
                    val contentUri = Uri.parse("content://com.sec.android.provider.badge/apps")
                    val contentValues = ContentValues().apply {
                        put("package", context.packageName)
                        put("class", launcherClass)
                        put("badgecount", count)
                    }
                    val updated = context.contentResolver.update(
                        contentUri,
                        contentValues,
                        "package=? AND class=?",
                        arrayOf(context.packageName, launcherClass)
                    )
                    if (updated == 0) {
                        context.contentResolver.insert(contentUri, contentValues)
                    }
                } catch (_: Exception) {}

                // 2. Xiaomi / MIUI / HyperOS Badge broadcast
                try {
                    val miuiIntent = Intent("android.intent.action.APPLICATION_MESSAGE_UPDATE").apply {
                        putExtra(
                            "android.intent.extra.update_application_component_name",
                            "${context.packageName}/$launcherClass"
                        )
                        putExtra(
                            "android.intent.extra.update_application_message_text",
                            if (count > 0) count.toString() else ""
                        )
                    }
                    context.sendBroadcast(miuiIntent)
                } catch (_: Exception) {}

                // 3. Sony Xperia
                try {
                    val sonyIntent = Intent("com.sonyericsson.home.action.UPDATE_BADGE").apply {
                        putExtra("com.sonyericsson.home.intent.extra.badge.PACKAGE_NAME", context.packageName)
                        putExtra("com.sonyericsson.home.intent.extra.badge.ACTIVITY_NAME", launcherClass)
                        putExtra("com.sonyericsson.home.intent.extra.badge.MESSAGE", if (count > 0) count.toString() else "")
                        putExtra("com.sonyericsson.home.intent.extra.badge.SHOW_MESSAGE", count > 0)
                    }
                    context.sendBroadcast(sonyIntent)
                } catch (_: Exception) {}

                // 4. Huawei / Honor
                try {
                    val bundle = Bundle().apply {
                        putString("package", context.packageName)
                        putString("class", launcherClass)
                        putInt("badgenumber", count)
                    }
                    context.contentResolver.call(
                        Uri.parse("content://com.huawei.android.launcher.settings/badge/"),
                        "change_badge",
                        null,
                        bundle
                    )
                } catch (_: Exception) {}

                // 5. OPPO / Realme ColorOS
                try {
                    val extras = Bundle().apply {
                        putInt("app_badge_count", count)
                    }
                    context.contentResolver.call(
                        Uri.parse("content://com.android.badge/badge"),
                        "setAppBadgeCount",
                        null,
                        extras
                    )
                } catch (_: Exception) {}

                // 6. Vivo OriginOS / FuntouchOS
                try {
                    val vivoIntent = Intent("launcher.action.CHANGE_APPLICATION_NOTIFICATION_NUM").apply {
                        putExtra("packageName", context.packageName)
                        putExtra("className", launcherClass)
                        putExtra("notificationNum", count)
                    }
                    context.sendBroadcast(vivoIntent)
                } catch (_: Exception) {}
            } catch (e: Exception) {
                Log.w(TAG, "Failed to update launcher badge: ${e.message}")
            }
        }

        fun showSystemNotification(
            context: Context,
            title: String,
            body: String,
            channelId: String = CHANNEL_ACTIVITY,
            notifId: Int = ((System.currentTimeMillis() % 70000L) + 1000L).toInt(),
            fromBankSync: Boolean = false,
            finoraAction: String? = null
        ): Boolean {
            return try {
                ensureNotificationChannels(context)
                if (!NotificationManagerCompat.from(context).areNotificationsEnabled()) {
                    return false
                }
                val safeNotifId = if (notifId == BADGE_NOTIFICATION_ID) BADGE_NOTIFICATION_ID - 1 else notifId
                val notificationManager =
                    context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    action = Intent.ACTION_MAIN
                    addCategory(Intent.CATEGORY_LAUNCHER)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP
                    if (fromBankSync) putExtra("from_bank_sync", true)
                    if (!finoraAction.isNullOrBlank()) putExtra("finora_action", finoraAction)
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    safeNotifId,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or
                        (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
                )

                val builder = NotificationCompat.Builder(context, channelId)
                    .setSmallIcon(R.drawable.finora_bank_notification)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                    .setPriority(
                        if (channelId == CHANNEL_BANK_SYNC) NotificationCompat.PRIORITY_HIGH
                        else NotificationCompat.PRIORITY_DEFAULT
                    )
                    .setGroup("finora_events_group")
                    .setAutoCancel(true)
                    .setContentIntent(pendingIntent)

                notificationManager.notify(safeNotifId, builder.build())
                true
            } catch (e: Exception) {
                Log.w(TAG, "Failed to show system notification: ${e.message}")
                false
            }
        }


        fun isAliveAndConnected(): Boolean {
            if (connected) return true
            val inst = instance ?: return false
            return try {
                inst.activeNotifications != null
            } catch (_: Exception) {
                false
            }
        }

        fun requestReconnect(context: Context) {
            try {
                val pm = context.packageManager
                val componentName = ComponentName(context, FinoraBankNotificationListenerService::class.java)
                pm.setComponentEnabledSetting(
                    componentName,
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    PackageManager.DONT_KILL_APP
                )
                pm.setComponentEnabledSetting(
                    componentName,
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                    PackageManager.DONT_KILL_APP
                )
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    try {
                        requestRebind(componentName)
                    } catch (_: Exception) {}
                }
            } catch (e: Exception) {
                Log.w(TAG, "Failed to request reconnect", e)
            }
        }

        fun acknowledge(context: Context, ids: List<String>) = synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val pending = JSONArray(prefs.getString(KEY_PENDING_NOTIFICATIONS, "[]"))
            val keep = JSONArray()
            for (i in 0 until pending.length()) {
                val raw = pending.getString(i)
                if (JSONObject(raw).optString("id") !in ids) keep.put(raw)
            }
            val handled = (prefs.getStringSet(KEY_HANDLED, emptySet()) ?: emptySet()).toMutableSet()
            handled.addAll(ids)
            // Keep IDs, not notification bodies, for replay prevention.
            val ok = prefs.edit().putString(KEY_PENDING_NOTIFICATIONS, keep.toString())
                .putStringSet(KEY_HANDLED, handled).commit()
            if (ok) {
                refreshCombinedBadge(context)
                FinoraWidgetHelper.syncNativePendingCount(context, keep.length())
                FinoraWidgetHelper.updateAllWidgets(context)
            }
            ok
        }

        // Set of known Vietnamese banking and wallet packages
        val BANK_PACKAGES = setOf(
            // Vietcombank
            "com.VCB",
            "com.vietcombank.mobile",
            // Techcombank
            "vn.com.techcombank.bb.app",
            "com.techcombank.mobile",
            // MB Bank
            "com.mbmobile",
            "com.mb.mbbank",
            // ACB
            "mobile.acb.com.vn",
            "com.acb.mobile",
            // VPBank
            "com.vnpay.vpbankonline",
            "com.vpbank.online",
            "com.vpbank.neo",
            // BIDV
            "com.vnpay.bidv",
            "com.bidv.smartbanking",
            // VietinBank
            "com.vietinbank.ipay",
            // TPBank
            "com.tpb.mb.gprsandroid",
            "com.tpbank.mobile",
            // Sacombank
            "com.vnpay.sacombank",
            "com.sacombank.mplus",
            // Agribank
            "com.vnpay.agribank",
            // VIB
            "com.vib.vibmobile",
            // HDBank
            "com.vnpay.hdbank",
            // MSB
            "com.vnpay.msb",
            // OCB
            "com.ocb.omni",
            // SHB
            "vn.shb.mbanking",
            // Eximbank
            "com.vnpay.eximbank",
            // SeABank
            "vn.com.seabank.mb1",
            // Digital banks
            "timo.vn.bank",
            "vn.timo",
            "xyz.be.cake",
            "com.cake.bank",
            "vn.liobank",
            "com.vnpay.vietcapitalbank",
            "com.kasikornbank.kplus.vn",
            "com.vnpay.agribankplus",
            "com.vib.myvib2",
            "vn.com.msb.smartBanking",
            "com.ocb.omni.app",
            "vn.com.lpb.lienviet24h",
            "vn.com.lpbank.mobile",
            "vn.com.abbank.mobile",
            "com.vnpay.abbank",
            "com.vnpay.baca",
            "com.vnpay.namabank",
            // NCB (Ngân hàng Quốc Dân) - iziMobile & iziBiz
            "com.ncb.bank",
            "com.ncb.izimobile",
            "vn.com.ncb.izimobile",
            "com.vnpay.ncb",
            "com.ncb.izibiz",
            "vn.com.ncb.izibiz",
            // Additional Vietnamese Banks & Digital Banks
            "vn.com.techcombank.bb.app",
            "com.mbmobile",
            "com.VCB",
            "com.vietinbank.ipay",
            "vn.com.bidv.smartbanking",
            "com.vnpay.bidv",
            "com.agribank.agribankplus",
            "com.vnpay.agribank",
            "vn.tpb.mb.g0sales",
            "com.tpb.mb.g0sales",
            "com.vnpay.vpbankonline",
            "vn.com.vpbank.neo",
            "com.scb.mobile",
            "com.hdbank.hdbank",
            "com.vnpay.hdbank",
            "com.vnpay.PvcomBank",
            "com.pvcombank.pvc",
            "vn.com.seabank.mb1",
            "com.seabank.seabankmobile",
            "vn.shb.mb",
            "com.shb.mb",
            "com.vnpay.shb",
            "vn.com.eximbank.edigi",
            "com.vnpay.eximbank",
            "com.oceanbank.easyocean",
            "com.vnpay.oceanbank",
            "com.kienlongbank.plus",
            "com.klb.mobile",
            "com.vnpay.klb",
            "com.vietabank.vietabank",
            "com.vnpay.vietabank",
            "com.baovietbank.baovietbank",
            "com.vnpay.baoviet",
            "com.pgbank.flex",
            "com.vnpay.pgbank",
            "com.saigonbank.saigonbankmobile",
            "com.vnpay.saigonbank",
            "vn.com.vietbank.digital",
            "com.vnpay.vietbank",
            "com.wooribank.smart.vn",
            "com.shinhan.global.vn.bank",
            "com.hsbc.hsbcvietnam",
            "scb.mobile.vn",
            "vn.uob.tmrw.app",
            "com.cimb.octovn",
            "vn.com.banviet.timo",
            "io.timo.app",
            "vn.cake.app",
            "vn.tnex.consumer",
            "vn.lio.bank",
            "com.kbank.kplusvn",
            "timo.vn.bank",
            "xyz.be.cake",
            "com.tpb.mb.gprsandroid",
            "mobile.acb.com.vn",
            "vn.shb.mbanking",
            "com.vib.vibmobile",
            "com.vnpay.sacombank",
            "com.vnpay.msb",
            "com.ocb.omni",
            "com.airpay.merchants",
            "com.shopeepay.vn",
            // Expanded VN bank & digital bank Android packages
            "com.vnpay.Agribank3g",
            "com.vpbank.vpbankonline",
            "vn.com.mbbank.biz",
            "com.sacombank.ewallet",
            "com.stb.sacombankpay",
            "com.lpb.lienviet24h",
            "com.ocb.omniapp",
            "com.vikki.bank",
            "vn.vikki.digitalbank",
            "com.vikki.app",
            "com.shb.mobile",
            "com.woori.won.vn",
            "vn.woori.won",
            "com.uob.mightyvn",
            "com.pvcombank.app",
            "com.pvcombank.mobile",
            "com.kienlongbank.mb",
            "com.kienlongbank.klbmobile",
            "com.publicbank.pbvn",
            "com.publicbank.pbengagevn",
            "com.indovinabank.ivb",
            "com.ivb.mobilebanking",
            "com.bvbank.digimi",
            "vn.bvbank.digimi",
            "vn.com.bacabank.mobile",
            "com.bab.retail",
            "vn.vnpt.vnptmoney",
            // E-Wallets
            "com.mservice.momotransfer",
            "com.mservice.momopay",
            "vn.com.vng.zalopay",
            "com.vng.zalopay",
            "com.b2c.bankplus",
            "com.bplus.vtpay",
            "com.viettel.viettelpay",
            "vn.vnpay.vnpay",
            "com.airpay",
            // E-Commerce (Shopee / TikTok Shop / Lazada)
            "com.shopee.vn",
            "com.ss.android.ugc.trill",
            "com.zhiliaoapp.musically",
            "com.lazada.android"
        )

        val ECOMMERCE_PACKAGES = setOf(
            "com.shopee.vn",
            "com.ss.android.ugc.trill",
            "com.zhiliaoapp.musically",
            "com.lazada.android"
        )

        // Android SMS / Messaging packages
        val SMS_PACKAGES = setOf(
            "com.google.android.apps.messaging",
            "com.samsung.android.messaging",
            "com.android.mms",
            "com.miui.mms",
            "com.oppo.mms",
            "com.coloros.mms",
            "com.oplus.mms",
            "com.vivo.mms",
            "com.huawei.message"
        )

        // Known bank names / sender aliases for SMS & push filtering
        val BANK_KEYWORDS = listOf(
            "vcb", "vcb digibank", "vietcombank",
            "techcombank", "tcb",
            "mbbank", "mb bank",
            "acb",
            "vpbank",
            "bidv",
            "vietinbank",
            "tpbank",
            "sacombank",
            "agribank",
            "vib",
            "hdbank",
            "msb",
            "ocb",
            "shb",
            "eximbank",
            "seabank",
            "cake",
            "timo",
            "liobank",
            "momo",
            "zalopay",
            "viettelmoney", "viettel money", "viettelpay",
            "vnpay", "namabank", "nam a bank", "bacabank", "bac a bank",
            "vietbank", "pvcombank", "ncb", "abbank", "kienlongbank",
            "bvbank", "vietcapitalbank", "saigonbank", "pgbank", "shinhan",
            "woori", "hsbc", "uob", "cimb", "publicbank", "vietabank", "shopeepay",
            "shopee", "tiktok", "tiktok shop", "lazada"
        )

        val MONEY_INDICATORS = listOf(
            "vnd", "vnd.", "đ", "₫",
            "gd:", "giao dich", "giao dịch",
            "so du", "số dư", "sd:",
            "bien dong", "biến động",
            "thanh toan", "thanh toán",
            "chuyen tien", "chuyển tiền", "chuyen khoan", "chuyển khoản",
            "nhan tien", "nhận tiền", "nhan duoc", "nhận được",
            "ghi no", "ghi co", "bao no", "bao co", "rut tien",
            "giao dich the", "gd the", "da dung",
            "credited", "debited", "spent", "charged"
        )

        private val DIACRITICS_REGEX = Regex("\\p{InCombiningDiacriticalMarks}+")
        private val SIGNED_AMOUNT_REGEX = Regex("(?<![\\d/.-])[+-]\\s*(?:(?:vnd|vnđ|d)\\s+)?\\d[\\d.,\\s]*(?:vnd|d\\b|dong)?", RegexOption.IGNORE_CASE)
        private val BALANCE_CLAUSE_REGEX = Regex("\\b(?:so\\s*du|sd\\s*[:=]|sd\\s+(?:kha\\s+dung|hien\\s+tai|cuoi|tk|tai\\s+khoan|vi|moi)|sdkd|sdtt|han\\s*muc\\s*(?:con\\s*lai|kha\\s*dung))\\b", RegexOption.IGNORE_CASE)
        private val PROMO_OR_NON_TX_REGEX = Regex(
            listOf(
                "uu dai", "khuyen mai", "voucher", "ma giam gia", "giam ngay", "giam den",
                "giam toi", "hoan den", "hoan ngay", "hoan toi", "hoan tien den", "hoan tien len den",
                "tang ngay", "tang den", "tang toi", "qua tang", "nhan qua", "doi qua",
                "combo uu dai", "khach hang moi", "diem loyalty", "loyalty", "tich diem", "diem thuong",
                "tang\\s+\\d[\\d.,]*\\s*diem", "nhan\\s+\\d[\\d.,]*\\s*diem",
                "gia tang tai san", "tro ly ai", "giao dich chung khoan", "soi chi so", "nam bat co hoi",
                "tai ung dung", "tai app", "tai tps", "trai nghiem", "mo tai khoan ngay",
                "co hoi trung", "trung thuong", "quay so", "vong quay", "mini game", "minigame",
                "flash sale", "sieu sale", "deal hot", "san deal", "sieu hoi",
                "mung sinh nhat", "chuc mung sinh nhat", "happy birthday",
                "dac quyen", "hang hoi vien",
                "mo the ngay", "mo the nhan", "phat hanh the", "nang han muc",
                "vay nhanh", "vay tin chap", "vay tieu dung", "goi vay", "han muc vay",
                "lai suat uu dai", "lai suat chi tu", "lai suat hap dan", "tra gop 0%",
                "mo so tiet kiem", "gui tiet kiem ngay", "tiet kiem online nhan",
                "kham pha ngay", "xem ngay", "nhan ngay", "bam de nhan", "tham gia ngay",
                "dang ky ngay", "mo ngay", "trai nghiem ngay", "san ngay",
                "chuong trinh", "the le", "doc quyen", "ban tin", "thong cao",
                "cap nhat ung dung", "phien ban moi", "bao tri he thong", "nang cap he thong",
                "dang nhap thanh cong", "dang nhap tren thiet bi", "thiet bi moi",
                "thay doi mat khau", "xac thuc sinh trac", "sinh trac hoc", "cap nhat cccd",
                "khong thanh cong", "that bai", "failed", "tu choi giao dich", "bi huy",
                "nhac lich", "den han thanh toan", "sap den han", "khao sat", "danh gia dich vu"
            ).joinToString("|"),
            RegexOption.IGNORE_CASE
        )

        fun foldVietnamese(input: String): String {
            if (input.isEmpty()) return ""
            val decomposed = Normalizer.normalize(input, Normalizer.Form.NFD)
            return DIACRITICS_REGEX.replace(decomposed, "")
                .replace('đ', 'd')
                .replace('Đ', 'D')
                .lowercase()
                .replace('−', '-')
                .replace('–', '-')
                .replace('₫', 'd')
        }

        /**
         * Returns true if notification is clearly a marketing/promo/ad/system notice
         * rather than an executed bank transaction or balance change.
         */
        fun isPromotionalOrNonFinancial(title: String, text: String): Boolean {
            val folded = foldVietnamese("$title $text")
            if (folded.isBlank()) return true

            val hasSignedDelta = SIGNED_AMOUNT_REGEX.containsMatchIn(folded)
            val hasBalanceClause = BALANCE_CLAUSE_REGEX.containsMatchIn(folded)
            val hasExecutedFluctuation = (hasSignedDelta && hasBalanceClause) ||
                (folded.contains("bien dong so du") && hasSignedDelta) ||
                (Regex("\\bgd\\s*[:=]?\\s*[+-]\\s*\\d").containsMatchIn(folded) && hasBalanceClause)

            // Explicit executed bank transaction always wins over incidental words in memo/ND
            if (hasExecutedFluctuation) return false

            // Drop promotional / marketing / loan / voucher / system / failed notices
            if (PROMO_OR_NON_TX_REGEX.containsMatchIn(folded)) return true

            // Must contain at least one digit AND a real financial movement signal
            val hasDigit = folded.any { it.isDigit() }
            if (!hasDigit) return true

            val hasMoneySignal = hasSignedDelta ||
                hasBalanceClause ||
                MONEY_INDICATORS.any { folded.contains(it) }
            return !hasMoneySignal
        }

        /**
         * Deterministic bank identity resolver prioritizing Android package name first.
         */
        fun resolveBankIdentity(pkg: String, title: String, text: String): Pair<String, String> {
            val p = pkg.trim().lowercase()
            val byPkg = when {
                p == "com.vcb" || p.contains("vietcombank") -> "vcb" to "Vietcombank"
                p.contains("techcombank") -> "techcombank" to "Techcombank"
                p.contains("mbmobile") || p.contains("mbbank") || p.startsWith("com.mb.") -> "mbbank" to "MB Bank"
                p.contains("acb") -> "acb" to "ACB"
                p.contains("vpbank") -> "vpbank" to "VPBank"
                p.contains("bidv") -> "bidv" to "BIDV"
                p.contains("vietinbank") || p.contains("ipay") -> "vietinbank" to "VietinBank"
                p.contains("tpb.") || p.contains("tpbank") -> "tpbank" to "TPBank"
                p.contains("sacombank") || p.contains("stb.") -> "sacombank" to "Sacombank"
                p.contains("agribank") -> "agribank" to "Agribank"
                p.contains("vib") || p.contains("myvib") -> "vib" to "VIB"
                p.contains("hdbank") -> "hdbank" to "HDBank"
                p.contains("msb") -> "msb" to "MSB"
                p.contains("ocb") && !p.contains("liobank") -> "ocb" to "OCB"
                p.contains("shb") -> "shb" to "SHB"
                p.contains("eximbank") || p.contains("edigi") -> "eximbank" to "Eximbank"
                p.contains("seabank") -> "seabank" to "SeABank"
                p.contains("lpbank") || p.contains("lienviet") || p.contains(".lpb.") -> "lpbank" to "LPBank"
                p.contains("abbank") -> "abbank" to "ABBANK"
                p.contains("baca") || p.contains(".bab.") -> "bacabank" to "Bac A Bank"
                p.contains("namabank") -> "namabank" to "Nam A Bank"
                p.contains("pvcombank") -> "pvcombank" to "PVcomBank"
                p.contains("ncb") || p.contains("izimobile") || p.contains("izibiz") -> "ncb" to "NCB"
                p.contains("kienlong") || p.contains("klb") || p.contains("ksbank") -> "kienlongbank" to "KienlongBank"
                p.contains("vietabank") -> "vietabank" to "VietABank"
                p.contains("baoviet") -> "baovietbank" to "BaoViet Bank"
                p.contains("vietbank") -> "vietbank" to "VietBank"
                p.contains("vietcapital") || p.contains("bvbank") || p.contains("digimi") || p.contains("banviet") -> "bvbank" to "BVBank"
                p.contains("saigonbank") -> "saigonbank" to "Saigonbank"
                p.contains("pgbank") -> "pgbank" to "PGBank"
                p.contains("oceanbank") || p.contains("mbv") -> "oceanbank" to "MBV (OceanBank)"
                p.contains("vikki") -> "vikki" to "Vikki Bank"
                p.contains("cake") -> "cake" to "Cake by VPBank"
                p.contains("timo") -> "timo" to "Timo"
                p.contains("tnex") -> "tnex" to "TNEX"
                p.contains("liobank") || p.contains("lio.bank") -> "liobank" to "Liobank"
                p.contains("shinhan") -> "shinhan" to "Shinhan Bank"
                p.contains("woori") -> "woori" to "Woori Bank"
                p.contains("hsbc") -> "hsbc" to "HSBC"
                p.contains("uob") || p.contains("tmrw") -> "uob" to "UOB"
                p.contains("cimb") || p.contains("octo") -> "cimb" to "CIMB"
                p.contains("kbank") || p.contains("kplus") || p.contains("kasikorn") -> "kbank" to "KBank"
                p.contains("publicbank") -> "publicbank" to "Public Bank"
                p.contains("indovina") || p.contains(".ivb") -> "ivb" to "Indovina Bank"
                p.contains("mservice") || p.contains("momo") -> "momo" to "Ví MoMo"
                p.contains("zalopay") -> "zalopay" to "ZaloPay"
                p.contains("vtpay") || p.contains("bankplus") || p.contains("viettelpay") -> "viettelmoney" to "Viettel Money"
                p.contains("vnpt") -> "vnptmoney" to "VNPT Money"
                p.contains("vn.vnpay") || p.contains("vnpay.wallet") || p.contains("vnpay.ewallet") -> "vnpay" to "VNPAY"
                p.contains("airpay") || p.contains("shopeepay") -> "shopeepay" to "ShopeePay"
                p.contains("payoo") -> "payoo" to "Payoo"
                p.contains("foxpay") -> "foxpay" to "Foxpay"
                else -> null
            }
            if (byPkg != null) return byPkg

            val folded = foldVietnamese("$title $text")
            return when {
                folded.contains("vietcombank") || Regex("\\bvcb\\b").containsMatchIn(folded) -> "vcb" to "Vietcombank"
                folded.contains("techcombank") || Regex("\\btcb\\b").containsMatchIn(folded) -> "techcombank" to "Techcombank"
                folded.contains("mbbank") || folded.contains("mb bank") || folded.contains("quan doi") -> "mbbank" to "MB Bank"
                folded.contains("vietinbank") || folded.contains("ipay") -> "vietinbank" to "VietinBank"
                folded.contains("bidv") -> "bidv" to "BIDV"
                folded.contains("vpbank") -> "vpbank" to "VPBank"
                folded.contains("acb") -> "acb" to "ACB"
                folded.contains("tpbank") -> "tpbank" to "TPBank"
                folded.contains("agribank") -> "agribank" to "Agribank"
                folded.contains("sacombank") -> "sacombank" to "Sacombank"
                folded.contains("vib") -> "vib" to "VIB"
                folded.contains("hdbank") -> "hdbank" to "HDBank"
                folded.contains("ncb") || folded.contains("izimobile") -> "ncb" to "NCB"
                folded.contains("momo") -> "momo" to "Ví MoMo"
                folded.contains("zalopay") -> "zalopay" to "ZaloPay"
                folded.contains("viettel money") || folded.contains("viettelpay") -> "viettelmoney" to "Viettel Money"
                title.isNotBlank() -> "bank" to title.trim()
                else -> "bank" to "Ngân hàng"
            }
        }

        // Callback hook to active MainActivity
        var onNotificationReceivedListener: ((JSONObject) -> Unit)? = null

        fun getPendingNotifications(context: Context): List<String> = synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val array = JSONArray(prefs.getString(KEY_PENDING_NOTIFICATIONS, "[]"))
            (0 until array.length()).map { array.getString(it) }
        }

        fun queueNotification(context: Context, jsonObj: JSONObject): Boolean = synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val id = jsonObj.getString("id")
            if (id in (prefs.getStringSet(KEY_HANDLED, emptySet()) ?: emptySet())) return@synchronized false
            val array = JSONArray(prefs.getString(KEY_PENDING_NOTIFICATIONS, "[]"))
            for (i in 0 until array.length()) {
                if (JSONObject(array.getString(i)).optString("id") == id) return@synchronized false
            }
            array.put(jsonObj.toString())
            // Never drop pending financial events just because the app has not opened.
            val ok = prefs.edit().putString(KEY_PENDING_NOTIFICATIONS, array.toString())
                .putLong("lastReceivedAt", jsonObj.getLong("timestamp")).commit()
            if (ok) {
                refreshCombinedBadge(context)
                FinoraWidgetHelper.syncNativePendingCount(context, array.length())
                FinoraWidgetHelper.updateAllWidgets(context)
            }
            ok
        }
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        ensureNotificationChannels(applicationContext)
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        instance = this
        connected = true
        onConnectionStatusChanged?.invoke(true)
        // Android can deliver notifications before Flutter starts listening.
        try { activeNotifications?.forEach { onNotificationPosted(it) } }
        catch (_: Exception) { /* Notification access may have been revoked. */ }
    }

    override fun onListenerDisconnected() {
        connected = false
        onConnectionStatusChanged?.invoke(false)
        super.onListenerDisconnected()
        requestReconnect(this)
    }

    override fun onDestroy() {
        instance = null
        connected = false
        onConnectionStatusChanged?.invoke(false)
        super.onDestroy()
    }

    private fun showCapturedNotification(context: Context, title: String, text: String, pkg: String = "") {
        try {
            ensureNotificationChannels(context)
            if (!NotificationManagerCompat.from(context).areNotificationsEnabled()) {
                return
            }
            val channelId = CHANNEL_BANK_SYNC
            val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_MAIN
                addCategory(Intent.CATEGORY_LAUNCHER)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("from_bank_sync", true)
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                System.currentTimeMillis().toInt(),
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or
                    (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
            )

            // Determine bank name deterministically from package first, then title/text
            val (_, bankName) = resolveBankIdentity(pkg, title, text)

            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val notifyExpense = prefs.getBoolean("finora_notify_bank_expense", true)
            val notifyIncome = prefs.getBoolean("finora_notify_bank_income", true)
            val notifyShowAmount = prefs.getBoolean("finora_notify_show_amount", true)

            val fullLower = "$title $text".lowercase()
            val isLikelyIncome = fullLower.contains("+") ||
                fullLower.contains("nhận") || fullLower.contains("nhan") ||
                fullLower.contains("cộng") || fullLower.contains("cong") ||
                fullLower.contains("chuyển đến") || fullLower.contains("chuyen den")
            if (isLikelyIncome && !notifyIncome) return
            if (!isLikelyIncome && !notifyExpense) return

            val notifTitle = "$bankName: Biến động số dư mới"
            val notifContent = if (!notifyShowAmount) {
                "Có biến động mới từ $bankName • Chạm để mở FINORA xem chi tiết."
            } else if (text.isNotBlank()) {
                text.lines().firstOrNull()?.take(70) ?: "Mở FINORA để kiểm tra và ghi vào sổ."
            } else {
                "Mở FINORA để kiểm tra và ghi vào sổ."
            }

            val builder = NotificationCompat.Builder(context, channelId)
                .setSmallIcon(R.drawable.finora_bank_notification)
                .setContentTitle(notifTitle)
                .setContentText(notifContent)
                .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)

            // Load app icon as large icon if available
            if (pkg.isNotEmpty()) {
                try {
                    val appIcon = context.packageManager.getApplicationIcon(pkg)
                    val bitmap = if (appIcon is BitmapDrawable) {
                        appIcon.bitmap
                    } else {
                        val w = appIcon.intrinsicWidth.coerceAtLeast(1)
                        val h = appIcon.intrinsicHeight.coerceAtLeast(1)
                        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
                        val canvas = Canvas(bmp)
                        appIcon.setBounds(0, 0, canvas.width, canvas.height)
                        appIcon.draw(canvas)
                        bmp
                    }
                    builder.setLargeIcon(bitmap)
                } catch (_: Exception) {}
            }

            if (pendingIntent != null) {
                builder.setContentIntent(pendingIntent)
            }

            val notifId = ((System.currentTimeMillis() % 70000L) + 1000L).toInt()
            notificationManager.notify(notifId, builder.build())
        } catch (e: Exception) {
            Log.e(TAG, "Failed to show captured notification: ${e.message}")
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
        if (sbn == null) return

        val pkg = sbn.packageName ?: return
        if (pkg == packageName) return
        val notification = sbn.notification ?: return
        if ((notification.flags and Notification.FLAG_GROUP_SUMMARY) != 0) return
        val extras = notification.extras ?: return

        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString() ?: ""
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString() ?: ""
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString() ?: ""
        val subText = extras.getCharSequence(Notification.EXTRA_SUB_TEXT)?.toString() ?: ""
        val summaryText = extras.getCharSequence(Notification.EXTRA_SUMMARY_TEXT)?.toString() ?: ""
        val infoText = extras.getCharSequence(Notification.EXTRA_INFO_TEXT)?.toString() ?: ""
        val lines = extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)?.joinToString("\n") ?: ""
        val messages = Notification.MessagingStyle.Message.getMessagesFromBundleArray(
            extras.getParcelableArray(Notification.EXTRA_MESSAGES)
        ).joinToString("\n") { it.text?.toString() ?: "" }
        val parts = listOf(bigText, lines, messages, text, subText, summaryText, infoText)
            .filter { it.isNotBlank() }
            .distinct()
        val combinedText = parts.filter { part -> parts.none { other -> other.length > part.length && other.contains(part) } }.joinToString("\n")

        if (title.isEmpty() && combinedText.isEmpty()) return

        val lowerTitle = title.lowercase()
        val lowerText = combinedText.lowercase()
        val combinedLower = "$lowerTitle $lowerText"

        // 1. Zero OTP Leakage Security Check: Never capture security codes or OTP
        if (combinedLower.contains("otp") || 
            combinedLower.contains("mã xác thực") || 
            combinedLower.contains("ma xac thuc") || 
            combinedLower.contains("smart otp") || 
            combinedLower.contains("password") || 
            combinedLower.contains("mật khẩu") || 
            combinedLower.contains("cảnh báo bảo mật") ||
            combinedLower.contains("mat khau") ||
            combinedLower.contains("verification code") ||
            combinedLower.contains("security code")) {
            return
        }

        // Financial source allowlist. Content mentioning a bank never grants
        // a shopping/chat app permission to create financial drafts.
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val walletsEnabled = prefs.getBoolean("finora_scan_ewallets", true)
        val walletPackages = setOf(
            "com.mservice.momotransfer", "com.mservice.momopay", "vn.momo.app",
            "vn.com.vng.zalopay", "com.vng.zalopay",
            "com.b2c.bankplus", "com.bplus.vtpay", "com.viettel.viettelpay",
            "vn.vnpay.vnpay", "vn.vnpay.ewallet",
            "com.airpay", "com.shopeepay.vn",
            "vn.payoo.app", "com.vnpt.epay", "vn.vnptpay.app",
            "vn.foxpay.app", "com.fpt.foxpay", "vn.moca.app"
        )
        val normalizedPackage = pkg.lowercase()
        val ncbPackageFallback = (normalizedPackage.startsWith("com.ncb.") ||
            normalizedPackage.startsWith("vn.com.ncb.")) &&
            !normalizedPackage.contains("otp")
        val directBank = (BANK_PACKAGES.any { it.lowercase() == normalizedPackage } || ncbPackageFallback) &&
            normalizedPackage !in ECOMMERCE_PACKAGES.map { it.lowercase() } &&
            normalizedPackage !in walletPackages.map { it.lowercase() }
        val directWallet = walletsEnabled && normalizedPackage in walletPackages.map { it.lowercase() }
        val walletSenders = setOf("momo", "zalopay", "viettelmoney", "viettel money", "viettelpay", "vnpay", "shopeepay")
        val trustedSmsSender = pkg in SMS_PACKAGES && BANK_KEYWORDS.any {
            it !in setOf("shopee", "tiktok", "tiktok shop", "lazada") &&
                (lowerTitle.contains(it) || it == lowerTitle.trim() || lowerText.contains(it)) &&
                (walletsEnabled || it !in walletSenders)
        }
        if (!directBank && !directWallet && !trustedSmsSender) return

        // 2. Drop ads, promotions, vouchers, loan offers, login alerts & non-financial pushes BEFORE queueing/notifying!
        if (isPromotionalOrNonFinancial(title, combinedText)) return

        val (resolvedBankCode, resolvedBankName) = resolveBankIdentity(pkg, title, combinedText)

        // No financial notification content in logcat.
        val eventTime = notification.`when`.takeIf { it > 0 } ?: sbn.postTime
        val fingerprint = "$pkg|${sbn.key}|$eventTime|$title|$combinedText"
        val eventId = MessageDigest.getInstance("SHA-256").digest(fingerprint.toByteArray())
            .joinToString("") { "%02x".format(it) }

        val json = JSONObject().apply {
            put("id", eventId)
            put("package", pkg)
            put("bankCode", resolvedBankCode)
            put("bankName", resolvedBankName)
            put("title", title)
            put("text", combinedText)
            put("timestamp", sbn.postTime)
        }

        // 1. Always queue locally so Flutter catches it even if background/killed
        if (!queueNotification(applicationContext, json)) return

        // 2. Show heads-up Android notification in system tray
        showCapturedNotification(applicationContext, title, combinedText, pkg)

        // 3. Notify active Flutter listener if foreground
        val listener = onNotificationReceivedListener
        if (listener != null) {
            try {
                listener(json)
            } catch (e: Exception) {
                Log.e(TAG, "Error invoking Flutter listener: ${e.message}")
            }
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        super.onNotificationRemoved(sbn)
    }
}
