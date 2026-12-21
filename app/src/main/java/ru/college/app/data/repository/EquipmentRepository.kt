package ru.college.app.data.repository

import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.dao.EquipmentDao
import ru.college.app.data.local.db.entities.EquipmentEntity

class EquipmentRepository(private val dao: EquipmentDao) {
    fun getAllFlow(): Flow<List<EquipmentEntity>> = dao.getAllFlow()
    suspend fun getAll(): List<EquipmentEntity> = dao.getAll()
    suspend fun insert(equipment: EquipmentEntity): Long = dao.insert(equipment)
}