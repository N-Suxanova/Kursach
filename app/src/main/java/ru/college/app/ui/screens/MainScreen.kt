package ru.college.app.ui.screens

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.ExitToApp
import androidx.compose.material.icons.filled.Language
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import ru.college.app.App
import ru.college.app.R
import ru.college.app.data.local.db.dao.FaultListRow
import ru.college.app.ui.viewmodel.FaultListViewModel
import ru.college.app.util.FaultPriority
import ru.college.app.util.FaultStatus
import ru.college.app.util.LocaleHelper
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MainScreen(
    onAddFault: () -> Unit,
    onOpenFault: (Int) -> Unit,
    onOpenEquipment: () -> Unit,
    onLogout: () -> Unit
) {
    val app = LocalContext.current.applicationContext as App
    val vm: FaultListViewModel = viewModel(factory = FaultListViewModel.factory(app.faultRepository))

    val faults by vm.faultsFlow.collectAsState(initial = emptyList())

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.main_title)) },
                actions = {
                    TextButton(onClick = onOpenEquipment) {
                        Text(stringResource(R.string.main_equipment))
                    }
                    IconButton(onClick = { LocaleHelper.toggle() }) {
                        Icon(
                            Icons.Default.Language,
                            contentDescription = stringResource(R.string.main_switch_language)
                        )
                    }
                    IconButton(onClick = {
                        app.sessionManager.clear()
                        onLogout()
                    }) {
                        Icon(Icons.Default.ExitToApp, contentDescription = stringResource(R.string.main_logout))
                    }
                }
            )
        },
        floatingActionButton = {
            FloatingActionButton(onClick = onAddFault) {
                Icon(Icons.Default.Add, contentDescription = stringResource(R.string.main_add_fault))
            }
        }
    ) { padding ->
        Column(Modifier.padding(padding).fillMaxSize()) {
            FilterRow(selected = vm.filter, onSelect = { vm.selectFilter(it) })

            if (faults.isEmpty()) {
                Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                    Text(stringResource(R.string.fault_empty))
                }
            } else {
                LazyColumn(
                    modifier = Modifier.fillMaxSize().padding(horizontal = 12.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    items(faults, key = { it.id }) { row ->
                        FaultCard(row = row, onClick = { onOpenFault(row.id) })
                    }
                }
            }
        }
    }
}

@Composable
private fun FilterRow(selected: String?, onSelect: (String?) -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 12.dp, vertical = 8.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        FilterChip(
            selected = selected == null,
            onClick = { onSelect(null) },
            label = { Text(stringResource(R.string.main_filter_all)) }
        )
        FaultStatus.ALL.forEach { s ->
            FilterChip(
                selected = selected == s,
                onClick = { onSelect(s) },
                label = { Text(statusLabel(s)) }
            )
        }
    }
}

@Composable
private fun FaultCard(row: FaultListRow, onClick: () -> Unit) {
    Card(modifier = Modifier.fillMaxWidth().clickable(onClick = onClick)) {
        Column(Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text(row.equipmentName, fontWeight = FontWeight.Bold)
                Text(statusLabel(row.status), color = MaterialTheme.colorScheme.primary)
            }
            Spacer(Modifier.height(4.dp))
            Text(row.description, maxLines = 2)
            Spacer(Modifier.height(4.dp))
            Text(
                text = "${stringResource(R.string.fault_priority)}: ${priorityLabel(row.priority)} · " +
                    formatDate(row.reportedAt),
                style = MaterialTheme.typography.bodySmall
            )
        }
    }
}

@Composable
fun priorityLabel(priority: String): String = when (priority) {
    FaultPriority.LOW -> stringResource(R.string.priority_low)
    FaultPriority.MEDIUM -> stringResource(R.string.priority_medium)
    FaultPriority.HIGH -> stringResource(R.string.priority_high)
    else -> priority
}

@Composable
fun statusLabel(status: String): String = when (status) {
    FaultStatus.NEW -> stringResource(R.string.status_new)
    FaultStatus.IN_PROGRESS -> stringResource(R.string.status_in_progress)
    FaultStatus.FIXED -> stringResource(R.string.status_fixed)
    else -> status
}

fun formatDate(timestamp: Long): String =
    SimpleDateFormat("dd.MM.yyyy HH:mm", Locale.getDefault()).format(Date(timestamp))