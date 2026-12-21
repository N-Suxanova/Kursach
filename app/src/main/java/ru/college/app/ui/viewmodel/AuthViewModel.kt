package ru.college.app.ui.viewmodel

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import ru.college.app.R
import ru.college.app.data.repository.UserRepository
import ru.college.app.util.Validators

class AuthViewModel(private val userRepository: UserRepository) : ViewModel() {

    var email by mutableStateOf("")
    var password by mutableStateOf("")
    var confirmPassword by mutableStateOf("")
    var errorRes by mutableStateOf<Int?>(null)
    var isLoading by mutableStateOf(false)

    fun login(onSuccess: (String) -> Unit) {
        errorRes = Validators.validateEmail(email) ?: Validators.validatePassword(password)
        if (errorRes != null) return
        isLoading = true
        viewModelScope.launch(Dispatchers.IO) {
            val ok = userRepository.login(email.trim(), password)
            withContext(Dispatchers.Main) {
                isLoading = false
                if (ok) {
                    onSuccess(email.trim())
                } else {
                    errorRes = R.string.error_invalid_credentials
                }
            }
        }
    }

    fun register(onSuccess: (String) -> Unit) {
        errorRes = Validators.validateEmail(email)
            ?: Validators.validatePassword(password)
                    ?: Validators.validatePasswordConfirm(password, confirmPassword)
        if (errorRes != null) return
        isLoading = true
        viewModelScope.launch(Dispatchers.IO) {
            val ok = userRepository.register(email.trim(), password)
            withContext(Dispatchers.Main) {
                isLoading = false
                if (ok) {
                    onSuccess(email.trim())
                } else {
                    errorRes = R.string.error_user_exists
                }
            }
        }
    }

    companion object {
        fun factory(repo: UserRepository): ViewModelProvider.Factory = viewModelFactory {
            initializer { AuthViewModel(repo) }
        }
    }
}