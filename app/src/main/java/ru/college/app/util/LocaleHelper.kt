package ru.college.app.util

import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat

object LocaleHelper {
    /**
     * Переключает язык приложения между русским и английским.
     * Вызывает пересоздание Activity — Compose UI обновится автоматически.
     */
    fun toggle() {
        val current = AppCompatDelegate.getApplicationLocales().toLanguageTags()
        val newLang = if (current.startsWith("en")) "ru" else "en"
        AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags(newLang))
    }
}