package ru.college.app.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import ru.college.app.App
import ru.college.app.R
import ru.college.app.ui.viewmodel.FaultDetailViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FaultDetailScreen(
    faultId: Int,
    onBack: () -> Unit,
    onEdit: () -> Unit
) {
    val app = LocalContext.current.applicationContext as App
    val vm: FaultDetailViewModel = viewModel(factory = FaultDetailViewModel.factory(app.faultRepository))

    var showDeleteDialog by remember { mutableStateOf(false) }

    LaunchedEffect(faultId) { vm.load(faultId) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.fault_detail_title)) },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = stringResource(R.string.common_back))
                    }
                },
                actions = {
                    IconButton(onClick = onEdit) {
                        Icon(Icons.Default.Edit, contentDescription = stringResource(R.string.fault_edit))
                    }
                    IconButton(onClick = { showDeleteDialog = true }) {
                        Icon(Icons.Default.Delete, contentDescription = stringResource(R.string.fault_delete))
                    }
                }
            )
        }
    ) { padding ->
        val fault = vm.fault
        if (fault == null) {
            Box(Modifier.padding(padding).fillMaxSize(), contentAlignment = Alignment.Center) {
                CircularProgressIndicator()
            }
        } else {
            Column(
                modifier = Modifier.padding(padding).padding(16.dp).fillMaxSize(),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                DetailRow(stringResource(R.string.fault_equipment), fault.equipmentName)
                DetailRow(stringResource(R.string.fault_description), fault.description)
                DetailRow(stringResource(R.string.fault_priority), priorityLabel(fault.priority))
                DetailRow(stringResource(R.string.fault_status), statusLabel(fault.status))
                DetailRow(stringResource(R.string.fault_reported_at), formatDate(fault.reportedAt))
                DetailRow(stringResource(R.string.fault_reported_by), fault.reportedBy)
            }
        }
    }

    if (showDeleteDialog) {
        AlertDialog(
            onDismissRequest = { showDeleteDialog = false },
            title = { Text(stringResource(R.string.fault_delete)) },
            text = { Text(stringResource(R.string.fault_delete) + "?") },
            confirmButton = {
                TextButton(onClick = {
                    showDeleteDialog = false
                    vm.delete(faultId) { onBack() }
                }) { Text(stringResource(R.string.fault_delete), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = {
                TextButton(onClick = { showDeleteDialog = false }) {
                    Text(stringResource(R.string.common_cancel))
                }
            }
        )
    }
}

@Composable
private fun DetailRow(label: String, value: String) {
    Column {
        Text(label, style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.primary)
        Text(value, style = MaterialTheme.typography.bodyLarge)
    }
}