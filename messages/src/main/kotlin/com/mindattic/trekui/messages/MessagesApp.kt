package com.mindattic.trekui.messages

import android.app.Application

/**
 * TrekUI Messages' Application: applies the launcher's last known interface before the first screen
 * draws, and creates the notification channels.
 */
class MessagesApp : Application() {
    override fun onCreate() {
        super.onCreate()
        MessagesTheme.applyCached(this)
        Notifier.ensureChannels(this)
        Contacts.watch(this)
    }
}
