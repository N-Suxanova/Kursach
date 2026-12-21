package ru.college.app.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import ru.college.app.App
import ru.college.app.R
import ru.college.app.ui.viewmodel.FaultEditViewModel
import ru.college.app.util.FaultPriority
import ru.college.app.util.FaultStatus

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FaultEditScreen(
    faultId: Int?,
    onDone: () -> Unit
) {
    val app = LocalContext.current.applicationContext as App
    val vm: FaultEditViewModel = viewModel(
        factory = FaultEditViewModel.factory(
            app.faultRepository, app.equipmentRepository, app.sessionManager
        )
    )
    val equipment by vm.equipmentFlow.collectAsState(initial = emptyList())

    LaunchedEffect(faultId) {
        if (faultId == null) vm.initNew() else vm.load(faultId)
    }

    var equipmentMenuOpen by remember { mutableStateOf(false) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        stringResource(
                            if (faultId == null) R.string.fault_add_title
                            else R.string.fault_edit_title
                        )
                    )
                },
                navigationIcon = {
                    IconButton(onClick = onDone) {
                        Icon(Icons.Default.ArrowBack, contentDescription = stringResource(R.string.common_back))
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier.padding(padding).padding(16.dp).fillMaxSize(),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            if (equipment.isEmpty()) {
                Text(
                    stringResource(R.string.fault_no_equipment_hint),
                    color = MaterialTheme.colorScheme.error
                )
            }

            Box {
                OutlinedButton(
                    onClick = { equipmentMenuOpen = true },
                    enabled = equipment.isNotEmpty(),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    val selected = equipment.find { it.id == vm.equipmentId }
                    Text(selected?.name ?: stringResource(R.string.fault_equipment))
                }
                DropdownMenu(
                    expanded = equipmentMenuOpen,
                    onDismissRequest = { equipmentMenuOpen = false }
                ) {
                    equipment.forEach { eq ->
                        DropdownMenuItem(
                            text = { Text("${eq.name} (${eq.model})") },
                            onClick = {
                                vm.equipmentId = eq.id
                                equipmentMenuOpen = false
                                vm.errorRes = null
                            }
                        )
                    }
                }
            }

            OutlinedTextField(
                value = vm.description,
                onValueChange = { vm.description = it; vm.errorRes = null },
                label = { Text(stringResource(R.string.fault_description)) },
                modifier = Modifier.fillMaxWidth().height(120.dp)
            )

            Text(stringResource(R.string.fault_priority), style = MaterialTheme.typography.labelLarge)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FaultPriority.ALL.forEach { p ->
                    FilterChip(
                        selected = vm.priority == p,
                        onClick = { vm.priority = p },
                        label = { Text(priorityLabel(p)) }
                    )
                }
            }

            Text(stringResource(R.string.fault_status), style = MaterialTheme.typography.labelLarge)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FaultStatus.ALL.forEach { s ->
                    FilterChip(
                        selected = vm.status == s,
                        onClick = { vm.status = s },
                        label = { Text(statusLabel(s)) }
                    )
                }
            }

            vm.errorRes?.let {
                Text(stringResource(it), color = MaterialTheme.colorScheme.error)
            }

            Spacer(Modifier.weight(1f))

            Button(
                onClick = { vm.save { onDone() } },
                enabled = equipment.isNotEmpty(),
                modifier = Modifier.fillMaxWidth()
            ) { Text(stringResource(R.string.fault_save)) }
        }
    }
}