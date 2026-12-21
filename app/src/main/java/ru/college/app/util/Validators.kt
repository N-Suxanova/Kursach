package ru.college.app.util

import ru.college.app.R

object Validators {
    private val EMAIL_REGEX = Regex("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")

    fun validateEmail(email: String): Int? = when {
        email.isBlank() -> R.string.error_email_empty
        !EMAIL_REGEX.matches(email.trim()) -> R.string.error_email_invalid
        else -> null
    }

    fun validatePassword(password: String): Int? = when {
        password.isEmpty() -> R.string.error_password_empty
        password.length < 6 -> R.string.error_password_short
        else -> null
    }

    fun validatePasswordConfirm(password: String, confirm: String): Int? = when {
        confirm.isEmpty() -> R.string.error_password_empty
        password != confirm -> R.string.error_password_mismatch
        else -> null
    }
}