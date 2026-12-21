package ru.college.app.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.ArrowBack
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
import ru.college.app.data.local.db.entities.EquipmentEntity
import ru.college.app.ui.viewmodel.EquipmentViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EquipmentScreen(onBack: () -> Unit) {
    val app = LocalContext.current.applicationContext as App
    val vm: EquipmentViewModel = viewModel(factory = EquipmentViewModel.factory(app.equipmentRepository))
    val items by vm.equipmentFlow.collectAsState(initial = emptyList())

    var showDialog by remember { mutableStateOf(false) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.equipment_title)) },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = stringResource(R.string.common_back))
                    }
                }
            )
        },
        floatingActionButton = {
            FloatingActionButton(onClick = { showDialog = true }) {
                Icon(Icons.Default.Add, contentDescription = stringResource(R.string.equipment_add))
            }
        }
    ) { padding ->
        if (items.isEmpty()) {
            Box(Modifier.padding(padding).fillMaxSize(), contentAlignment = Alignment.Center) {
                Text(stringResource(R.string.equipment_empty))
            }
        } else {
            LazyColumn(
                modifier = Modifier.padding(padding).fillMaxSize().padding(12.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(items, key = { it.id }) { eq ->
                    EquipmentCard(eq)
                }
            }
        }
    }

    if (showDialog) {
        AddEquipmentDialog(
            onDismiss = { showDialog = false },
            onConfirm = { name, model, workshop ->
                vm.add(name, model, workshop)
                showDialog = false
            }
        )
    }
}

@Composable
private fun EquipmentCard(eq: EquipmentEntity) {
    Card(Modifier.fillMaxWidth()) {
        Column(Modifier.padding(16.dp)) {
            Text(eq.name, fontWeight = FontWeight.Bold)
            Text("${stringResource(R.string.equipment_model)}: ${eq.model}")
            Text("${stringResource(R.string.equipment_workshop)}: ${eq.workshop}")
        }
    }
}

@Composable
private fun AddEquipmentDialog(
    onDismiss: () -> Unit,
    onConfirm: (String, String, String) -> Unit
) {
    var name by remember { mutableStateOf("") }
    var model by remember { mutableStateOf("") }
    var workshop by remember { mutableStateOf("") }
    var error by remember { mutableStateOf<Int?>(null) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.equipment_add)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it; error = null },
                    label = { Text(stringResource(R.string.equipment_name)) },
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = model,
                    onValueChange = { model = it; error = null },
                    label = { Text(stringResource(R.string.equipment_model)) },
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = workshop,
                    onValueChange = { workshop = it; error = null },
                    label = { Text(stringResource(R.string.equipment_workshop)) },
                    modifier = Modifier.fillMaxWidth()
                )
                error?.let {
                    Text(stringResource(it), color = MaterialTheme.colorScheme.error)
                }
            }
        },
        confirmButton = {
            TextButton(onClick = {
                error = when {
                    name.isBlank() -> R.string.error_equipment_name_empty
                    model.isBlank() -> R.string.error_equipment_model_empty
                    workshop.isBlank() -> R.string.error_equipment_workshop_empty
                    else -> null
                }
                if (error == null) onConfirm(name, model, workshop)
            }) { Text(stringResource(R.string.equipment_save)) }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) { Text(stringResource(R.string.common_cancel)) }
        }
    )
}