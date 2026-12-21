package ru.college.app.util

import java.security.MessageDigest

object PasswordHasher {
    fun hash(password: String): String {
        val md = MessageDigest.getInstance("SHA-256")
        return md.digest(password.toByteArray()).joinToString("") { "%02x".format(it) }
    }
}