package ru.college.app.data.local.db.dao

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.entities.FaultEntity

data class FaultListRow(
    val id: Int,
    val equipmentName: String,
    val description: String,
    val priority: String,
    val status: String,
    val reportedAt: Long,
    val reportedBy: String,
    val assignedTo: String?
)

@Dao
interface FaultDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insert(fault: FaultEntity): Long

    @Update
    suspend fun update(fault: FaultEntity)

    @Delete
    suspend fun delete(fault: FaultEntity)

    @Query("DELETE FROM faults WHERE id = :id")
    suspend fun deleteById(id: Int)

    @Query("SELECT * FROM faults WHERE id = :id LIMIT 1")
    suspend fun getEntityById(id: Int): FaultEntity?

    @Query(
        """
        SELECT f.id AS id, e.name AS equipmentName, f.description AS description,
               f.priority AS priority, f.status AS status, f.reported_at AS reportedAt,
               f.reported_by AS reportedBy, f.assigned_to AS assignedTo
        FROM faults f INNER JOIN equipment e ON f.equipment_id = e.id
        WHERE (:status IS NULL OR f.status = :status)
        ORDER BY f.reported_at DESC
        """
    )
    fun getFaultsFlow(status: String? = null): Flow<List<FaultListRow>>

    @Query(
        """
        SELECT f.id AS id, e.name AS equipmentName, f.description AS description,
               f.priority AS priority, f.status AS status, f.reported_at AS reportedAt,
               f.reported_by AS reportedBy, f.assigned_to AS assignedTo
        FROM faults f INNER JOIN equipment e ON f.equipment_id = e.id
        WHERE f.id = :id LIMIT 1
        """
    )
    suspend fun getFaultById(id: Int): FaultListRow?
}