package ru.college.app.navigation

sealed class Screen(val route: String) {
    object Login : Screen("login")
    object Register : Screen("register")
    object Main : Screen("main")
    object Equipment : Screen("equipment")
    object FaultDetail : Screen("fault_detail/{id}") {
        fun create(id: Int) = "fault_detail/$id"
    }
    object FaultEdit : Screen("fault_edit?id={id}") {
        fun create(id: Int? = null) = if (id == null) "fault_edit?id=-1" else "fault_edit?id=$id"
    }
}