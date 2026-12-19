package com.example.n150serv

import android.annotation.SuppressLint
import android.os.Bundle
import android.webkit.WebChromeClient
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.ComponentActivity
import androidx.activity.OnBackPressedCallback
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView

// Классический сайт N150 в локальной сети
private const val SITE_URL = "http://192.168.31.138:8090/"

class MainActivity : ComponentActivity() {
    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        title = "N150 SERV"
        setContent { MaterialTheme { N150WebView(this) } }
    }
}

@Composable
fun N150WebView(activity: MainActivity) {
    val progress = remember { mutableIntStateOf(0) }
    val webRef = remember { mutableStateOf<WebView?>(null) }

    DisposableEffect(Unit) {
        val callback = object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {
                if (webRef.value?.canGoBack() == true) webRef.value?.goBack()
                else activity.finish()
            }
        }
        activity.onBackPressedDispatcher.addCallback(callback)
        onDispose { callback.remove() }
    }

    Column(Modifier.fillMaxSize()) {
        if (progress.intValue < 100) {
            LinearProgressIndicator(
                progress = progress.intValue / 100f,
                modifier = Modifier.fillMaxWidth()
            )
        }
        AndroidView(
            factory = { ctx ->
                WebView(ctx).apply {
                    settings.javaScriptEnabled = true
                    settings.domStorageEnabled = true
                    settings.loadsImagesAutomatically = true
                    settings.mediaPlaybackRequiresUserGesture = false
                    settings.mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW
                    webViewClient = WebViewClient()
                    webChromeClient = object : WebChromeClient() {
                        override fun onProgressChanged(view: WebView?, newProgress: Int) {
                            progress.intValue = newProgress
                        }
                    }
                    loadUrl(SITE_URL)
                    webRef.value = this
                }
            },
            modifier = Modifier.weight(1f).fillMaxWidth()
        )
    }
}
