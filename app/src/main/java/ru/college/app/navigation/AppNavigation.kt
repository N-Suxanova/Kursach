package ru.college.app.navigation

import androidx.compose.runtime.Composable
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import ru.college.app.ui.screens.EquipmentScreen
import ru.college.app.ui.screens.FaultDetailScreen
import ru.college.app.ui.screens.FaultEditScreen
import ru.college.app.ui.screens.LoginScreen
import ru.college.app.ui.screens.MainScreen
import ru.college.app.ui.screens.RegisterScreen

@Composable
fun AppNavigation() {
    val navController = rememberNavController()

    NavHost(navController = navController, startDestination = Screen.Login.route) {
        composable(Screen.Login.route) {
            LoginScreen(
                onSuccessLogin = {
                    navController.navigate(Screen.Main.route) {
                        popUpTo(Screen.Login.route) { inclusive = true }
                    }
                },
                onNavigateToRegister = { navController.navigate(Screen.Register.route) }
            )
        }
        composable(Screen.Register.route) {
            RegisterScreen(
                onSuccess = {
                    navController.navigate(Screen.Main.route) {
                        popUpTo(Screen.Login.route) { inclusive = true }
                    }
                },
                onBack = { navController.popBackStack() }
            )
        }
        composable(Screen.Main.route) {
            MainScreen(
                onAddFault = { navController.navigate(Screen.FaultEdit.create(null)) },
                onOpenFault = { id -> navController.navigate(Screen.FaultDetail.create(id)) },
                onOpenEquipment = { navController.navigate(Screen.Equipment.route) },
                onLogout = {
                    navController.navigate(Screen.Login.route) {
                        popUpTo(Screen.Main.route) { inclusive = true }
                    }
                }
            )
        }
        composable(Screen.Equipment.route) {
            EquipmentScreen(onBack = { navController.popBackStack() })
        }
        composable(
            route = Screen.FaultDetail.route,
            arguments = listOf(navArgument("id") { type = NavType.IntType })
        ) { entry ->
            val id = entry.arguments?.getInt("id") ?: -1
            FaultDetailScreen(
                faultId = id,
                onBack = { navController.popBackStack() },
                onEdit = { navController.navigate(Screen.FaultEdit.create(id)) }
            )
        }
        composable(
            route = Screen.FaultEdit.route,
            arguments = listOf(navArgument("id") {
                type = NavType.IntType
                defaultValue = -1
            })
        ) { entry ->
            val id = entry.arguments?.getInt("id")?.takeIf { it > 0 }
            FaultEditScreen(
                faultId = id,
                onDone = { navController.popBackStack() }
            )
        }
    }
}