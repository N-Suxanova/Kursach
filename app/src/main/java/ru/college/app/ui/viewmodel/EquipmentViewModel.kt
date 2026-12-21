package ru.college.app.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch
import ru.college.app.data.local.db.entities.EquipmentEntity
import ru.college.app.data.repository.EquipmentRepository

class EquipmentViewModel(private val repo: EquipmentRepository) : ViewModel() {

    val equipmentFlow: Flow<List<EquipmentEntity>> = repo.getAllFlow()

    fun add(name: String, model: String, workshop: String) {
        viewModelScope.launch {
            repo.insert(
                EquipmentEntity(
                    name = name.trim(),
                    model = model.trim(),
                    workshop = workshop.trim(),
                    commissionedAt = System.currentTimeMillis()
                )
            )
        }
    }

    companion object {
        fun factory(repo: EquipmentRepository): ViewModelProvider.Factory = viewModelFactory {
            initializer { EquipmentViewModel(repo) }
        }
    }
}