package com.mindattic.trekui.messages

import android.content.BroadcastReceiver
import android.util.Log
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Background threads for provider work, so SMS/MMS writes never run on the main thread: one for services
 * and screens (including slow work such as MMS image compression), and a separate one for broadcast
 * receivers, so a receiver's `goAsync` work never waits behind the UI's and times out. Each runs in order.
 */
internal object Background {
    private val IO: ExecutorService = Executors.newSingleThreadExecutor { r ->
        Thread(r, "messages-io").apply { isDaemon = true }
    }
    private val RECEIVERS: ExecutorService = Executors.newSingleThreadExecutor { r ->
        Thread(r, "messages-rx").apply { isDaemon = true }
    }

    /** Runs [work] in the background. */
    @Suppress("TooGenericExceptionCaught") // any throw would otherwise take the whole app down
    fun run(work: () -> Unit) {
        IO.execute {
            try {
                work()
            } catch (e: RuntimeException) {
                // an uncaught throw here would kill the whole app (e.g. the SMS role lost mid-send)
                Log.w("Background", "background work failed", e)
            }
        }
    }

    /** Runs a receiver's [work] on the receivers' thread and finishes [pending] afterwards. */
    fun run(pending: BroadcastReceiver.PendingResult, work: () -> Unit) {
        RECEIVERS.execute {
            try {
                work()
            } finally {
                pending.finish()
            }
        }
    }
}
