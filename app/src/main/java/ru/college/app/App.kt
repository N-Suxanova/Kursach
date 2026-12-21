package ru.college.app

import android.app.Application
import ru.college.app.data.local.db.AppDatabase
import ru.college.app.data.repository.EquipmentRepository
import ru.college.app.data.repository.FaultRepository
import ru.college.app.data.repository.UserRepository
import ru.college.app.util.SessionManager

class App : Application() {
    val database by lazy { AppDatabase.getInstance(this) }
    val userRepository by lazy { UserRepository(database.userDao()) }
    val equipmentRepository by lazy { EquipmentRepository(database.equipmentDao()) }
    val faultRepository by lazy { FaultRepository(database.faultDao()) }
    val sessionManager by lazy { SessionManager(this) }
}