package ru.college.app.util

object FaultPriority {
    const val LOW = "low"
    const val MEDIUM = "medium"
    const val HIGH = "high"
    val ALL = listOf(LOW, MEDIUM, HIGH)
}

object FaultStatus {
    const val NEW = "new"
    const val IN_PROGRESS = "in_progress"
    const val FIXED = "fixed"
    val ALL = listOf(NEW, IN_PROGRESS, FIXED)
}