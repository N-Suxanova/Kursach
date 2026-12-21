package ru.college.app.ui.viewmodel

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.flatMapLatest
import ru.college.app.data.local.db.dao.FaultListRow
import ru.college.app.data.repository.FaultRepository

@OptIn(ExperimentalCoroutinesApi::class)
class FaultListViewModel(private val repo: FaultRepository) : ViewModel() {

    private val statusFilter = MutableStateFlow<String?>(null)

    var filter by mutableStateOf<String?>(null)

    fun selectFilter(value: String?) {
        filter = value
        statusFilter.value = value
    }

    val faultsFlow: Flow<List<FaultListRow>> =
        statusFilter.flatMapLatest { repo.getFaultsFlow(it) }

    companion object {
        fun factory(repo: FaultRepository): ViewModelProvider.Factory = viewModelFactory {
            initializer { FaultListViewModel(repo) }
        }
    }
}