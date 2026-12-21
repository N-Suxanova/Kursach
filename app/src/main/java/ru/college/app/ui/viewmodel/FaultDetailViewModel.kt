package ru.college.app.ui.viewmodel

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import kotlinx.coroutines.launch
import ru.college.app.data.local.db.dao.FaultListRow
import ru.college.app.data.repository.FaultRepository

class FaultDetailViewModel(private val repo: FaultRepository) : ViewModel() {

    var fault by mutableStateOf<FaultListRow?>(null)

    fun load(id: Int) {
        viewModelScope.launch {
            fault = repo.getById(id)
        }
    }

    fun delete(id: Int, onDeleted: () -> Unit) {
        viewModelScope.launch {
            repo.deleteById(id)
            onDeleted()
        }
    }

    companion object {
        fun factory(repo: FaultRepository): ViewModelProvider.Factory = viewModelFactory {
            initializer { FaultDetailViewModel(repo) }
        }
    }
}