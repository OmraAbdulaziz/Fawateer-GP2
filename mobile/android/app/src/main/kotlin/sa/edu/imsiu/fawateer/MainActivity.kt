package sa.edu.imsiu.fawateer

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createReceiptsChannel()
    }

    // Android 8+ shows a notification only through a "channel". HIGH importance makes a new-receipt
    // or deadline push appear at the top of the screen, with sound. The user can change it in Settings.
    private fun createReceiptsChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel("receipts", "Receipts and deadlines", NotificationManager.IMPORTANCE_HIGH)
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }
}
