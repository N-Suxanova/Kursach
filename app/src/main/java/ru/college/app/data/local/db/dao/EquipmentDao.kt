package ru.college.app.data.local.db.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.entities.EquipmentEntity

@Dao
interface EquipmentDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insert(equipment: EquipmentEntity): Long

    @Query("SELECT * FROM equipment ORDER BY name ASC")
    fun getAllFlow(): Flow<List<EquipmentEntity>>

    @Query("SELECT * FROM equipment ORDER BY name ASC")
    suspend fun getAll(): List<EquipmentEntity>
}