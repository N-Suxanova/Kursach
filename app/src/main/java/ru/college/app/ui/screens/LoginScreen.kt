package ru.college.app.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Language
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import ru.college.app.App
import ru.college.app.R
import ru.college.app.ui.viewmodel.AuthViewModel
import ru.college.app.util.LocaleHelper

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LoginScreen(
    onSuccessLogin: () -> Unit,
    onNavigateToRegister: () -> Unit
) {
    val app = LocalContext.current.applicationContext as App
    val vm: AuthViewModel = viewModel(factory = AuthViewModel.factory(app.userRepository))

    var emailError by remember { mutableStateOf<Int?>(null) }
    var passwordError by remember { mutableStateOf<Int?>(null) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.login_title)) },
                actions = {
                    IconButton(onClick = { LocaleHelper.toggle() }) {
                        Icon(
                            Icons.Default.Language,
                            contentDescription = stringResource(R.string.main_switch_language)
                        )
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier
                .padding(padding)
                .padding(24.dp)
                .fillMaxSize(),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            OutlinedTextField(
                value = vm.email,
                onValueChange = { vm.email = it; emailError = null; vm.errorRes = null },
                label = { Text(stringResource(R.string.login_email)) },
                isError = emailError != null,
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
                modifier = Modifier.fillMaxWidth()
            )
            emailError?.let { Text(stringResource(it), color = MaterialTheme.colorScheme.error) }

            Spacer(Modifier.height(12.dp))

            OutlinedTextField(
                value = vm.password,
                onValueChange = { vm.password = it; passwordError = null; vm.errorRes = null },
                label = { Text(stringResource(R.string.login_password)) },
                visualTransformation = PasswordVisualTransformation(),
                isError = passwordError != null,
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
                modifier = Modifier.fillMaxWidth()
            )
            passwordError?.let { Text(stringResource(it), color = MaterialTheme.colorScheme.error) }

            vm.errorRes?.let {
                Spacer(Modifier.height(8.dp))
                Text(stringResource(it), color = MaterialTheme.colorScheme.error)
            }

            Spacer(Modifier.height(20.dp))

            Button(
                onClick = { vm.login { email -> app.sessionManager.saveUser(email); onSuccessLogin() } },
                enabled = !vm.isLoading,
                modifier = Modifier.fillMaxWidth()
            ) {
                if (vm.isLoading) CircularProgressIndicator(Modifier.size(20.dp), strokeWidth = 2.dp)
                else Text(stringResource(R.string.login_button))
            }

            TextButton(onClick = onNavigateToRegister) {
                Text(stringResource(R.string.login_to_register))
            }
        }
    }
}