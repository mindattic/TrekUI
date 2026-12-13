package com.mindattic.trekui.messages

import android.Manifest
import android.content.Context
import android.database.ContentObserver
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract
import com.mindattic.trekui.messages.data.PhoneNumbers
import java.util.concurrent.ConcurrentHashMap

/**
 * Display names for addresses (contacts PhoneLookup, cached per comparison key for the process). Falls
 * back to the address itself when READ_CONTACTS is missing or nothing matches. Lookups block: call off
 * the main thread.
 */
internal object Contacts {
    private val CACHE = ConcurrentHashMap<String, String>()
    private const val NONE = ""

    /** The contact name for [address], or the address itself. */
    fun name(c: Context, address: String?): String = lookup(c, address) ?: PhoneNumbers.normalize(address)

    /** Names of every participant joined by ", ". */
    fun names(c: Context, addresses: List<String>): String = addresses.joinToString(", ") { name(c, it) }

    /** Forgets cached names (after the user edits contacts). */
    fun clear() {
        CACHE.clear()
    }

    /**
     * Clears the cache whenever the contacts change, so a contact added or renamed while the app runs
     * shows its new name. Called once from [MessagesApp].
     */
    fun watch(c: Context) {
        val observer = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) = clear()
        }
        try {
            c.contentResolver.registerContentObserver(ContactsContract.Contacts.CONTENT_URI, true, observer)
        } catch (ignored: RuntimeException) {
            // no contacts provider (or not allowed): names stay cached for the process
        }
    }

    private fun lookup(c: Context, address: String?): String? {
        val key = PhoneNumbers.key(address)
        if (key.isEmpty()) return null
        CACHE[key]?.let { return it.ifEmpty { null } }
        var found: String? = null
        // without the permission, don't remember the miss: the name must appear once it is granted
        if (c.checkSelfPermission(Manifest.permission.READ_CONTACTS) != PackageManager.PERMISSION_GRANTED) return null
        if (PhoneNumbers.isPhoneLike(PhoneNumbers.normalize(address))) {
            val uri = Uri.withAppendedPath(
                ContactsContract.PhoneLookup.CONTENT_FILTER_URI,
                Uri.encode(PhoneNumbers.normalize(address)),
            )
            try {
                c.contentResolver.query(uri, arrayOf(ContactsContract.PhoneLookup.DISPLAY_NAME), null, null, null)?.use { cur ->
                    if (cur.moveToFirst()) found = cur.getString(0)
                }
            } catch (ignored: RuntimeException) {
                // provider missing or permission revoked: fall back to the number
            }
        }
        CACHE[key] = found ?: NONE
        return found
    }
}
