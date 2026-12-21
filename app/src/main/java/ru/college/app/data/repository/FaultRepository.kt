package ru.college.app.data.repository

import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.dao.FaultDao
import ru.college.app.data.local.db.dao.FaultListRow
import ru.college.app.data.local.db.entities.FaultEntity

class FaultRepository(private val dao: FaultDao) {
    fun getFaultsFlow(status: String?): Flow<List<FaultListRow>> = dao.getFaultsFlow(status)
    suspend fun getById(id: Int): FaultListRow? = dao.getFaultById(id)
    suspend fun getEntityById(id: Int): FaultEntity? = dao.getEntityById(id)
    suspend fun insert(fault: FaultEntity): Long = dao.insert(fault)
    suspend fun update(fault: FaultEntity) = dao.update(fault)
    suspend fun deleteById(id: Int) = dao.deleteById(id)
}