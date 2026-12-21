package ru.college.app.data.repository

import ru.college.app.data.local.db.dao.UserDao
import ru.college.app.data.local.db.entities.UserEntity
import ru.college.app.util.PasswordHasher

class UserRepository(private val userDao: UserDao) {

    suspend fun register(email: String, password: String): Boolean {
        if (userDao.getUserByEmail(email) != null) return false
        userDao.registerUser(UserEntity(email = email, passwordHash = PasswordHasher.hash(password)))
        return true
    }

    suspend fun login(email: String, password: String): Boolean {
        val user = userDao.getUserByEmail(email) ?: return false
        return user.passwordHash == PasswordHasher.hash(password)
    }
}