package ru.college.app.util

import android.content.Context

class SessionManager(context: Context) {
    private val prefs = context.getSharedPreferences("session", Context.MODE_PRIVATE)

    fun saveUser(email: String) = prefs.edit().putString("email", email).apply()
    fun getUser(): String? = prefs.getString("email", null)
    fun clear() = prefs.edit().remove("email").apply()
}