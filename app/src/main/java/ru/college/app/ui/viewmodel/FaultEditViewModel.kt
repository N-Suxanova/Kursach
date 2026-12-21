package ru.college.app.ui.viewmodel

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch
import ru.college.app.R
import ru.college.app.data.local.db.entities.EquipmentEntity
import ru.college.app.data.local.db.entities.FaultEntity
import ru.college.app.data.repository.EquipmentRepository
import ru.college.app.data.repository.FaultRepository
import ru.college.app.util.FaultPriority
import ru.college.app.util.FaultStatus
import ru.college.app.util.SessionManager

class FaultEditViewModel(
    private val faultRepo: FaultRepository,
    private val equipmentRepo: EquipmentRepository,
    private val session: SessionManager
) : ViewModel() {

    var faultId by mutableStateOf<Int?>(null)
    var equipmentId by mutableStateOf<Int?>(null)
    var description by mutableStateOf("")
    var priority by mutableStateOf(FaultPriority.MEDIUM)
    var status by mutableStateOf(FaultStatus.NEW)
    var reportedBy by mutableStateOf("")
    var errorRes by mutableStateOf<Int?>(null)

    val equipmentFlow: Flow<List<EquipmentEntity>> = equipmentRepo.getAllFlow()

    fun initNew() {
        reportedBy = session.getUser() ?: ""
        faultId = null
        equipmentId = null
        description = ""
        priority = FaultPriority.MEDIUM
        status = FaultStatus.NEW
    }

    fun load(id: Int) {
        viewModelScope.launch {
            val entity = faultRepo.getEntityById(id) ?: return@launch
            faultId = entity.id
            equipmentId = entity.equipmentId
            description = entity.description
            priority = entity.priority
            status = entity.status
            reportedBy = entity.reportedBy
        }
    }

    fun save(onSaved: () -> Unit) {
        if (description.isBlank()) {
            errorRes = R.string.error_fault_description_empty
            return
        }
        if (equipmentId == null) {
            errorRes = R.string.error_equipment_empty
            return
        }
        viewModelScope.launch {
            val existingId = faultId
            if (existingId == null) {
                faultRepo.insert(
                    FaultEntity(
                        equipmentId = equipmentId!!,
                        description = description.trim(),
                        priority = priority,
                        status = status,
                        reportedAt = System.currentTimeMillis(),
                        reportedBy = reportedBy
                    )
                )
            } else {
                val old = faultRepo.getEntityById(existingId)
                faultRepo.update(
                    FaultEntity(
                        id = existingId,
                        equipmentId = equipmentId!!,
                        description = description.trim(),
                        priority = priority,
                        status = status,
                        reportedAt = old?.reportedAt ?: System.currentTimeMillis(),
                        reportedBy = old?.reportedBy ?: reportedBy,
                        assignedTo = old?.assignedTo
                    )
                )
            }
            onSaved()
        }
    }

    companion object {
        fun factory(
            faultRepo: FaultRepository,
            equipmentRepo: EquipmentRepository,
            session: SessionManager
        ): ViewModelProvider.Factory = viewModelFactory {
            initializer { FaultEditViewModel(faultRepo, equipmentRepo, session) }
        }
    }
}