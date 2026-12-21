# ============================================================
#  setup-kursach.ps1
#  Создаёт/перезаписывает исходники Android-приложения
#  «Учёт неисправностей промышленного оборудования»
#  Язык: ru + en, Room, MVVM, Compose, Navigation
# ============================================================

$ErrorActionPreference = "Stop"

$root     = "C:\Users\nurse\AndroidStudioProjects\Kursach"
$app      = Join-Path $root "app"
$src      = Join-Path $app "src\main"
$java     = Join-Path $src "java\ru\college\app"
$res      = Join-Path $src "res"
$values   = Join-Path $res "values"
$valuesEn = Join-Path $res "values-en"
$xmlRes   = Join-Path $res "xml"

if (-not (Test-Path $root)) {
    Write-Error "Папка проекта не найдена: $root. Сначала создайте проект Kursach в Android Studio."
    exit 1
}
if (-not (Test-Path $app)) {
    Write-Host "ВНИМАНИЕ: папка 'app' не найдена. Убедитесь, что проект создан через Empty Compose Activity."
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-Utf8File {
    param([string]$Path, [string]$Content)
    $dir = Split-Path $Path -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
    Write-Host "  OK  $Path"
}

$dirs = @(
    $java,
    (Join-Path $java "util"),
    (Join-Path $java "data\local\db\entities"),
    (Join-Path $java "data\local\db\dao"),
    (Join-Path $java "data\repository"),
    (Join-Path $java "navigation"),
    (Join-Path $java "ui\theme"),
    (Join-Path $java "ui\viewmodel"),
    (Join-Path $java "ui\screens"),
    $res, $values, $valuesEn, $xmlRes
)
foreach ($d in $dirs) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

Write-Host ""
Write-Host "=== 1. build.gradle.kts (app) ==="

Write-Utf8File (Join-Path $app "build.gradle.kts") @'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("com.google.devtools.ksp") version "1.9.22-1.0.17"
}

android {
    namespace = "ru.college.app"
    compileSdk = 34

    defaultConfig {
        applicationId = "ru.college.app"
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildFeatures { compose = true }
    composeOptions { kotlinCompilerExtensionVersion = "1.5.8" }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}

dependencies {
    implementation("androidx.core:core-ktx:1.12.0")
    implementation("androidx.appcompat:appcompat:1.6.1")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.7.0")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.7.0")
    implementation("androidx.activity:activity-compose:1.8.2")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.3")

    implementation(platform("androidx.compose:compose-bom:2024.02.00"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-graphics")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
    implementation("androidx.navigation:navigation-compose:2.7.7")

    implementation("androidx.room:room-runtime:2.6.1")
    implementation("androidx.room:room-ktx:2.6.1")
    ksp("androidx.room:room-compiler:2.6.1")
}
'@

Write-Host ""
Write-Host "=== 2. AndroidManifest.xml ==="

Write-Utf8File (Join-Path $src "AndroidManifest.xml") @'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:name=".App"
        android:allowBackup="true"
        android:label="@string/app_name"
        android:localeConfig="@xml/locales_config"
        android:supportsRtl="true"
        android:theme="@style/Theme.App">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
'@

Write-Host ""
Write-Host "=== 3. res/xml/locales_config.xml ==="

Write-Utf8File (Join-Path $xmlRes "locales_config.xml") @'
<?xml version="1.0" encoding="utf-8"?>
<locale-config xmlns:android="http://schemas.android.com/apk/res/android">
    <locale android:name="ru"/>
    <locale android:name="en"/>
</locale-config>
'@

Write-Host ""
Write-Host "=== 4. res/values/colors.xml, themes.xml ==="

Write-Utf8File (Join-Path $values "colors.xml") @'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="primary">#1E88E5</color>
    <color name="primary_dark">#1565C0</color>
    <color name="background">#F5F5F5</color>
    <color name="surface">#FFFFFF</color>
    <color name="error">#D32F2F</color>
</resources>
'@

Write-Utf8File (Join-Path $values "themes.xml") @'
<resources>
    <style name="Theme.App" parent="Theme.AppCompat.Light.NoActionBar">
        <item name="android:statusBarColor">@color/primary_dark</item>
    </style>
</resources>
'@

Write-Host ""
Write-Host "=== 5. res/values/strings.xml (RU) ==="

Write-Utf8File (Join-Path $values "strings.xml") @'
<resources>
    <string name="app_name">Учёт неисправностей</string>

    <string name="login_title">Вход</string>
    <string name="login_email">Email</string>
    <string name="login_password">Пароль</string>
    <string name="login_button">Войти</string>
    <string name="login_to_register">Нет аккаунта? Зарегистрироваться</string>

    <string name="register_title">Регистрация</string>
    <string name="register_confirm_password">Подтвердите пароль</string>
    <string name="register_button">Зарегистрироваться</string>
    <string name="register_to_login">Уже есть аккаунт? Войти</string>

    <string name="main_title">Неисправности</string>
    <string name="main_equipment">Оборудование</string>
    <string name="main_logout">Выход</string>
    <string name="main_add_fault">Добавить неисправность</string>
    <string name="main_filter_all">Все</string>
    <string name="main_switch_language">Сменить язык</string>

    <string name="equipment_title">Оборудование</string>
    <string name="equipment_add">Добавить оборудование</string>
    <string name="equipment_name">Наименование</string>
    <string name="equipment_model">Модель</string>
    <string name="equipment_workshop">Цех</string>
    <string name="equipment_empty">Оборудование ещё не добавлено</string>
    <string name="equipment_save">Сохранить</string>

    <string name="fault_description">Описание неисправности</string>
    <string name="fault_priority">Приоритет</string>
    <string name="fault_status">Статус</string>
    <string name="fault_equipment">Оборудование</string>
    <string name="fault_reported_at">Дата регистрации</string>
    <string name="fault_reported_by">Зарегистрировал</string>
    <string name="fault_edit_title">Редактирование неисправности</string>
    <string name="fault_add_title">Новая неисправность</string>
    <string name="fault_save">Сохранить</string>
    <string name="fault_delete">Удалить</string>
    <string name="fault_detail_title">Неисправность</string>
    <string name="fault_edit">Редактировать</string>
    <string name="fault_empty">Неисправностей нет</string>
    <string name="fault_no_equipment_hint">Сначала добавьте оборудование во вкладке «Оборудование»</string>

    <string name="priority_low">Низкий</string>
    <string name="priority_medium">Средний</string>
    <string name="priority_high">Высокий</string>

    <string name="status_new">Новая</string>
    <string name="status_in_progress">В работе</string>
    <string name="status_fixed">Устранена</string>

    <string name="error_email_empty">Введите email</string>
    <string name="error_email_invalid">Некорректный email</string>
    <string name="error_password_empty">Введите пароль</string>
    <string name="error_password_short">Пароль должен быть не менее 6 символов</string>
    <string name="error_password_mismatch">Пароли не совпадают</string>
    <string name="error_user_exists">Пользователь с таким email уже существует</string>
    <string name="error_invalid_credentials">Неверный email или пароль</string>
    <string name="error_fault_description_empty">Введите описание неисправности</string>
    <string name="error_equipment_empty">Выберите оборудование</string>
    <string name="error_equipment_name_empty">Введите наименование</string>
    <string name="error_equipment_model_empty">Введите модель</string>
    <string name="error_equipment_workshop_empty">Введите цех</string>

    <string name="common_cancel">Отмена</string>
    <string name="common_back">Назад</string>
    <string name="common_ok">OK</string>

    <!-- Seed data -->
    <string name="seed_equipment_1_name">Станок токарный</string>
    <string name="seed_equipment_1_model">16К20</string>
    <string name="seed_equipment_1_workshop">Цех №1</string>
    <string name="seed_equipment_2_name">Компрессор</string>
    <string name="seed_equipment_2_model">КВ-5</string>
    <string name="seed_equipment_2_workshop">Цех №2</string>
    <string name="seed_fault_1_description">Повышенная вибрация при работе</string>
</resources>
'@

Write-Host ""
Write-Host "=== 6. res/values-en/strings.xml (EN) ==="

Write-Utf8File (Join-Path $valuesEn "strings.xml") @'
<resources>
    <string name="app_name">Equipment Faults</string>

    <string name="login_title">Login</string>
    <string name="login_email">Email</string>
    <string name="login_password">Password</string>
    <string name="login_button">Sign in</string>
    <string name="login_to_register">No account? Sign up</string>

    <string name="register_title">Registration</string>
    <string name="register_confirm_password">Confirm password</string>
    <string name="register_button">Sign up</string>
    <string name="register_to_login">Already have an account? Sign in</string>

    <string name="main_title">Faults</string>
    <string name="main_equipment">Equipment</string>
    <string name="main_logout">Logout</string>
    <string name="main_add_fault">Add fault</string>
    <string name="main_filter_all">All</string>
    <string name="main_switch_language">Switch language</string>

    <string name="equipment_title">Equipment</string>
    <string name="equipment_add">Add equipment</string>
    <string name="equipment_name">Name</string>
    <string name="equipment_model">Model</string>
    <string name="equipment_workshop">Workshop</string>
    <string name="equipment_empty">No equipment added yet</string>
    <string name="equipment_save">Save</string>

    <string name="fault_description">Fault description</string>
    <string name="fault_priority">Priority</string>
    <string name="fault_status">Status</string>
    <string name="fault_equipment">Equipment</string>
    <string name="fault_reported_at">Reported at</string>
    <string name="fault_reported_by">Reported by</string>
    <string name="fault_edit_title">Edit fault</string>
    <string name="fault_add_title">New fault</string>
    <string name="fault_save">Save</string>
    <string name="fault_delete">Delete</string>
    <string name="fault_detail_title">Fault</string>
    <string name="fault_edit">Edit</string>
    <string name="fault_empty">No faults</string>
    <string name="fault_no_equipment_hint">Add equipment first in the Equipment tab</string>

    <string name="priority_low">Low</string>
    <string name="priority_medium">Medium</string>
    <string name="priority_high">High</string>

    <string name="status_new">New</string>
    <string name="status_in_progress">In progress</string>
    <string name="status_fixed">Fixed</string>

    <string name="error_email_empty">Enter email</string>
    <string name="error_email_invalid">Invalid email</string>
    <string name="error_password_empty">Enter password</string>
    <string name="error_password_short">Password must be at least 6 characters</string>
    <string name="error_password_mismatch">Passwords do not match</string>
    <string name="error_user_exists">User with this email already exists</string>
    <string name="error_invalid_credentials">Invalid email or password</string>
    <string name="error_fault_description_empty">Enter fault description</string>
    <string name="error_equipment_empty">Select equipment</string>
    <string name="error_equipment_name_empty">Enter name</string>
    <string name="error_equipment_model_empty">Enter model</string>
    <string name="error_equipment_workshop_empty">Enter workshop</string>

    <string name="common_cancel">Cancel</string>
    <string name="common_back">Back</string>
    <string name="common_ok">OK</string>

    <string name="seed_equipment_1_name">Lathe</string>
    <string name="seed_equipment_1_model">16K20</string>
    <string name="seed_equipment_1_workshop">Workshop 1</string>
    <string name="seed_equipment_2_name">Compressor</string>
    <string name="seed_equipment_2_model">KV-5</string>
    <string name="seed_equipment_2_workshop">Workshop 2</string>
    <string name="seed_fault_1_description">Excessive vibration during operation</string>
</resources>
'@

Write-Host ""
Write-Host "=== 7. Kotlin: App, MainActivity, util ==="

Write-Utf8File (Join-Path $java "App.kt") @'
package ru.college.app

import android.app.Application
import ru.college.app.data.local.db.AppDatabase
import ru.college.app.data.repository.EquipmentRepository
import ru.college.app.data.repository.FaultRepository
import ru.college.app.data.repository.UserRepository
import ru.college.app.util.SessionManager

class App : Application() {
    val database by lazy { AppDatabase.getInstance(this) }
    val userRepository by lazy { UserRepository(database.userDao()) }
    val equipmentRepository by lazy { EquipmentRepository(database.equipmentDao()) }
    val faultRepository by lazy { FaultRepository(database.faultDao()) }
    val sessionManager by lazy { SessionManager(this) }
}
'@

Write-Utf8File (Join-Path $java "MainActivity.kt") @'
package ru.college.app

import android.os.Bundle
import androidx.activity.compose.setContent
import androidx.appcompat.app.AppCompatActivity
import ru.college.app.navigation.AppNavigation
import ru.college.app.ui.theme.AppTheme

class MainActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            AppTheme {
                AppNavigation()
            }
        }
    }
}
'@

Write-Utf8File (Join-Path $java "util\PasswordHasher.kt") @'
package ru.college.app.util

import java.security.MessageDigest

object PasswordHasher {
    fun hash(password: String): String {
        val md = MessageDigest.getInstance("SHA-256")
        return md.digest(password.toByteArray()).joinToString("") { "%02x".format(it) }
    }
}
'@

Write-Utf8File (Join-Path $java "util\FaultConstants.kt") @'
package ru.college.app.util

object FaultPriority {
    const val LOW = "low"
    const val MEDIUM = "medium"
    const val HIGH = "high"
    val ALL = listOf(LOW, MEDIUM, HIGH)
}

object FaultStatus {
    const val NEW = "new"
    const val IN_PROGRESS = "in_progress"
    const val FIXED = "fixed"
    val ALL = listOf(NEW, IN_PROGRESS, FIXED)
}
'@

Write-Utf8File (Join-Path $java "util\Validators.kt") @'
package ru.college.app.util

import ru.college.app.R

object Validators {
    private val EMAIL_REGEX = Regex("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")

    fun validateEmail(email: String): Int? = when {
        email.isBlank() -> R.string.error_email_empty
        !EMAIL_REGEX.matches(email.trim()) -> R.string.error_email_invalid
        else -> null
    }

    fun validatePassword(password: String): Int? = when {
        password.isEmpty() -> R.string.error_password_empty
        password.length < 6 -> R.string.error_password_short
        else -> null
    }

    fun validatePasswordConfirm(password: String, confirm: String): Int? = when {
        confirm.isEmpty() -> R.string.error_password_empty
        password != confirm -> R.string.error_password_mismatch
        else -> null
    }
}
'@

Write-Utf8File (Join-Path $java "util\SessionManager.kt") @'
package ru.college.app.util

import android.content.Context

class SessionManager(context: Context) {
    private val prefs = context.getSharedPreferences("session", Context.MODE_PRIVATE)

    fun saveUser(email: String) = prefs.edit().putString("email", email).apply()
    fun getUser(): String? = prefs.getString("email", null)
    fun clear() = prefs.edit().remove("email").apply()
}
'@

Write-Utf8File (Join-Path $java "util\LocaleHelper.kt") @'
package ru.college.app.util

import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat

object LocaleHelper {
    /**
     * Переключает язык приложения между русским и английским.
     * Вызывает пересоздание Activity — Compose UI обновится автоматически.
     */
    fun toggle() {
        val current = AppCompatDelegate.getApplicationLocales().toLanguageTags()
        val newLang = if (current.startsWith("en")) "ru" else "en"
        AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags(newLang))
    }
}
'@

Write-Host ""
Write-Host "=== 8. Room: entities, dao, database ==="

Write-Utf8File (Join-Path $java "data\local\db\entities\UserEntity.kt") @'
package ru.college.app.data.local.db.entities

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.Index
import androidx.room.PrimaryKey

@Entity(tableName = "users", indices = [Index(value = ["email"], unique = true)])
data class UserEntity(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    @ColumnInfo(name = "email") val email: String,
    @ColumnInfo(name = "password_hash") val passwordHash: String
)
'@

Write-Utf8File (Join-Path $java "data\local\db\entities\EquipmentEntity.kt") @'
package ru.college.app.data.local.db.entities

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "equipment")
data class EquipmentEntity(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    @ColumnInfo(name = "name") val name: String,
    @ColumnInfo(name = "model") val model: String,
    @ColumnInfo(name = "workshop") val workshop: String,
    @ColumnInfo(name = "commissioned_at") val commissionedAt: Long
)
'@

Write-Utf8File (Join-Path $java "data\local\db\entities\FaultEntity.kt") @'
package ru.college.app.data.local.db.entities

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey

@Entity(
    tableName = "faults",
    foreignKeys = [
        ForeignKey(
            entity = EquipmentEntity::class,
            parentColumns = ["id"],
            childColumns = ["equipment_id"],
            onDelete = ForeignKey.CASCADE
        )
    ],
    indices = [Index("equipment_id")]
)
data class FaultEntity(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    @ColumnInfo(name = "equipment_id") val equipmentId: Int,
    @ColumnInfo(name = "description") val description: String,
    @ColumnInfo(name = "priority") val priority: String,
    @ColumnInfo(name = "status") val status: String,
    @ColumnInfo(name = "reported_at") val reportedAt: Long,
    @ColumnInfo(name = "reported_by") val reportedBy: String,
    @ColumnInfo(name = "assigned_to") val assignedTo: String? = null
)
'@

Write-Utf8File (Join-Path $java "data\local\db\dao\UserDao.kt") @'
package ru.college.app.data.local.db.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import ru.college.app.data.local.db.entities.UserEntity

@Dao
interface UserDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun registerUser(user: UserEntity): Long

    @Query("SELECT * FROM users WHERE email = :email LIMIT 1")
    suspend fun getUserByEmail(email: String): UserEntity?
}
'@

Write-Utf8File (Join-Path $java "data\local\db\dao\EquipmentDao.kt") @'
package ru.college.app.data.local.db.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.entities.EquipmentEntity

@Dao
interface EquipmentDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insert(equipment: EquipmentEntity): Long

    @Query("SELECT * FROM equipment ORDER BY name ASC")
    fun getAllFlow(): Flow<List<EquipmentEntity>>

    @Query("SELECT * FROM equipment ORDER BY name ASC")
    suspend fun getAll(): List<EquipmentEntity>
}
'@

Write-Utf8File (Join-Path $java "data\local\db\dao\FaultDao.kt") @'
package ru.college.app.data.local.db.dao

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.entities.FaultEntity

data class FaultListRow(
    val id: Int,
    val equipmentName: String,
    val description: String,
    val priority: String,
    val status: String,
    val reportedAt: Long,
    val reportedBy: String,
    val assignedTo: String?
)

@Dao
interface FaultDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insert(fault: FaultEntity): Long

    @Update
    suspend fun update(fault: FaultEntity)

    @Delete
    suspend fun delete(fault: FaultEntity)

    @Query("DELETE FROM faults WHERE id = :id")
    suspend fun deleteById(id: Int)

    @Query("SELECT * FROM faults WHERE id = :id LIMIT 1")
    suspend fun getEntityById(id: Int): FaultEntity?

    @Query(
        """
        SELECT f.id AS id, e.name AS equipmentName, f.description AS description,
               f.priority AS priority, f.status AS status, f.reported_at AS reportedAt,
               f.reported_by AS reportedBy, f.assigned_to AS assignedTo
        FROM faults f INNER JOIN equipment e ON f.equipment_id = e.id
        WHERE (:status IS NULL OR f.status = :status)
        ORDER BY f.reported_at DESC
        """
    )
    fun getFaultsFlow(status: String? = null): Flow<List<FaultListRow>>

    @Query(
        """
        SELECT f.id AS id, e.name AS equipmentName, f.description AS description,
               f.priority AS priority, f.status AS status, f.reported_at AS reportedAt,
               f.reported_by AS reportedBy, f.assigned_to AS assignedTo
        FROM faults f INNER JOIN equipment e ON f.equipment_id = e.id
        WHERE f.id = :id LIMIT 1
        """
    )
    suspend fun getFaultById(id: Int): FaultListRow?
}
'@

Write-Utf8File (Join-Path $java "data\local\db\AppDatabase.kt") @'
package ru.college.app.data.local.db

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.sqlite.db.SupportSQLiteDatabase
import ru.college.app.R
import ru.college.app.data.local.db.dao.EquipmentDao
import ru.college.app.data.local.db.dao.FaultDao
import ru.college.app.data.local.db.dao.UserDao
import ru.college.app.data.local.db.entities.EquipmentEntity
import ru.college.app.data.local.db.entities.FaultEntity
import ru.college.app.data.local.db.entities.UserEntity
import ru.college.app.util.FaultPriority
import ru.college.app.util.FaultStatus
import ru.college.app.util.PasswordHasher

@Database(
    entities = [UserEntity::class, EquipmentEntity::class, FaultEntity::class],
    version = 1,
    exportSchema = false
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun userDao(): UserDao
    abstract fun equipmentDao(): EquipmentDao
    abstract fun faultDao(): FaultDao

    companion object {
        @Volatile
        private var INSTANCE: AppDatabase? = null

        fun getInstance(context: Context): AppDatabase =
            INSTANCE ?: synchronized(this) {
                INSTANCE ?: Room.databaseBuilder(
                    context.applicationContext,
                    AppDatabase::class.java,
                    "college_app.db"
                )
                    .addCallback(seedCallback(context.applicationContext))
                    .build()
                    .also { INSTANCE = it }
            }

        /** Демо-данные: пользователь admin@college.ru / 123456 */
        private fun seedCallback(context: Context) = object : RoomDatabase.Callback() {
            override fun onCreate(db: SupportSQLiteDatabase) {
                super.onCreate(db)
                val hash = PasswordHasher.hash("123456")
                db.execSQL(
                    "INSERT INTO users (email, password_hash) VALUES (?, ?)",
                    arrayOf("admin@college.ru", hash)
                )
                val now = System.currentTimeMillis()
                db.execSQL(
                    "INSERT INTO equipment (name, model, workshop, commissioned_at) VALUES (?, ?, ?, ?)",
                    arrayOf(
                        context.getString(R.string.seed_equipment_1_name),
                        context.getString(R.string.seed_equipment_1_model),
                        context.getString(R.string.seed_equipment_1_workshop),
                        now
                    )
                )
                db.execSQL(
                    "INSERT INTO equipment (name, model, workshop, commissioned_at) VALUES (?, ?, ?, ?)",
                    arrayOf(
                        context.getString(R.string.seed_equipment_2_name),
                        context.getString(R.string.seed_equipment_2_model),
                        context.getString(R.string.seed_equipment_2_workshop),
                        now
                    )
                )
                db.execSQL(
                    "INSERT INTO faults (equipment_id, description, priority, status, reported_at, reported_by) " +
                        "VALUES (?, ?, ?, ?, ?, ?)",
                    arrayOf(
                        1,
                        context.getString(R.string.seed_fault_1_description),
                        FaultPriority.HIGH,
                        FaultStatus.NEW,
                        now,
                        "admin@college.ru"
                    )
                )
            }
        }
    }
}
'@

Write-Host ""
Write-Host "=== 9. Repositories ==="

Write-Utf8File (Join-Path $java "data\repository\UserRepository.kt") @'
package ru.college.app.data.repository

import ru.college.app.data.local.db.dao.UserDao
import ru.college.app.data.local.db.entities.UserEntity
import ru.college.app.util.PasswordHasher

class UserRepository(private val userDao: UserDao) {

    suspend fun register(email: String, password: String): Boolean {
        if (userDao.getUserByEmail(email) != null) return false
        userDao.registerUser(UserEntity(email = email, passwordHash = PasswordHasher.hash(password)))
        return true
    }

    suspend fun login(email: String, password: String): Boolean {
        val user = userDao.getUserByEmail(email) ?: return false
        return user.passwordHash == PasswordHasher.hash(password)
    }
}
'@

Write-Utf8File (Join-Path $java "data\repository\EquipmentRepository.kt") @'
package ru.college.app.data.repository

import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.dao.EquipmentDao
import ru.college.app.data.local.db.entities.EquipmentEntity

class EquipmentRepository(private val dao: EquipmentDao) {
    fun getAllFlow(): Flow<List<EquipmentEntity>> = dao.getAllFlow()
    suspend fun getAll(): List<EquipmentEntity> = dao.getAll()
    suspend fun insert(equipment: EquipmentEntity): Long = dao.insert(equipment)
}
'@

Write-Utf8File (Join-Path $java "data\repository\FaultRepository.kt") @'
package ru.college.app.data.repository

import kotlinx.coroutines.flow.Flow
import ru.college.app.data.local.db.dao.FaultDao
import ru.college.app.data.local.db.dao.FaultListRow
import ru.college.app.data.local.db.entities.FaultEntity

class FaultRepository(private val dao: FaultDao) {
    fun getFaultsFlow(status: String?): Flow<List<FaultListRow>> = dao.getFaultsFlow(status)
    suspend fun getById(id: Int): FaultListRow? = dao.getFaultById(id)
    suspend fun getEntityById(id: Int): FaultEntity? = dao.getEntityById(id)
    suspend fun insert(fault: FaultEntity): Long = dao.insert(fault)
    suspend fun update(fault: FaultEntity) = dao.update(fault)
    suspend fun deleteById(id: Int) = dao.deleteById(id)
}
'@

Write-Host ""
Write-Host "=== 10. Navigation & Theme ==="

Write-Utf8File (Join-Path $java "navigation\Screen.kt") @'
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
'@

Write-Utf8File (Join-Path $java "navigation\AppNavigation.kt") @'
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
'@

Write-Utf8File (Join-Path $java "ui\theme\Theme.kt") @'
package ru.college.app.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val LightColors = lightColorScheme(
    primary = Color(0xFF1E88E5),
    onPrimary = Color.White,
    primaryContainer = Color(0xFFBBDEFB),
    secondary = Color(0xFF546E7A),
    background = Color(0xFFF5F5F5),
    surface = Color.White,
    error = Color(0xFFD32F2F)
)

@Composable
fun AppTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = LightColors, content = content)
}
'@

Write-Host ""
Write-Host "=== 11. ViewModels ==="

Write-Utf8File (Join-Path $java "ui\viewmodel\AuthViewModel.kt") @'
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
            isLoading = false
            if (ok) {
                onSuccess(email.trim())
            } else {
                errorRes = R.string.error_invalid_credentials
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
            isLoading = false
            if (ok) {
                onSuccess(email.trim())
            } else {
                errorRes = R.string.error_user_exists
            }
        }
    }

    companion object {
        fun factory(repo: UserRepository): ViewModelProvider.Factory = viewModelFactory {
            initializer { AuthViewModel(repo) }
        }
    }
}
'@

Write-Utf8File (Join-Path $java "ui\viewmodel\FaultListViewModel.kt") @'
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
        set(value) {
            field = value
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
'@

Write-Utf8File (Join-Path $java "ui\viewmodel\FaultDetailViewModel.kt") @'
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
'@

Write-Utf8File (Join-Path $java "ui\viewmodel\FaultEditViewModel.kt") @'
package ru.college.app.ui.viewmodel

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch
import ru.college.app.R
import ru.college.app.data.local.db.entities.EquipmentEntity
import ru.college.app.data.local.db.entities.FaultEntity
import ru.college.app.data.repository.EquipmentRepository
import ru.college.app.data.repository.FaultRepository
import ru.college.app.util.FaultPriority
import ru.college.app.util.FaultStatus
import ru.college.app.util.SessionManager

class FaultEditViewModel(
    private val faultRepo: FaultRepository,
    private val equipmentRepo: EquipmentRepository,
    private val session: SessionManager
) : ViewModel() {

    var faultId by mutableStateOf<Int?>(null)
    var equipmentId by mutableStateOf<Int?>(null)
    var description by mutableStateOf("")
    var priority by mutableStateOf(FaultPriority.MEDIUM)
    var status by mutableStateOf(FaultStatus.NEW)
    var reportedBy by mutableStateOf("")
    var errorRes by mutableStateOf<Int?>(null)

    val equipmentFlow: Flow<List<EquipmentEntity>> = equipmentRepo.getAllFlow()

    fun initNew() {
        reportedBy = session.getUser() ?: ""
        faultId = null
        equipmentId = null
        description = ""
        priority = FaultPriority.MEDIUM
        status = FaultStatus.NEW
    }

    fun load(id: Int) {
        viewModelScope.launch {
            val entity = faultRepo.getEntityById(id) ?: return@launch
            faultId = entity.id
            equipmentId = entity.equipmentId
            description = entity.description
            priority = entity.priority
            status = entity.status
            reportedBy = entity.reportedBy
        }
    }

    fun save(onSaved: () -> Unit) {
        if (description.isBlank()) {
            errorRes = R.string.error_fault_description_empty
            return
        }
        if (equipmentId == null) {
            errorRes = R.string.error_equipment_empty
            return
        }
        viewModelScope.launch {
            val existingId = faultId
            if (existingId == null) {
                faultRepo.insert(
                    FaultEntity(
                        equipmentId = equipmentId!!,
                        description = description.trim(),
                        priority = priority,
                        status = status,
                        reportedAt = System.currentTimeMillis(),
                        reportedBy = reportedBy
                    )
                )
            } else {
                val old = faultRepo.getEntityById(existingId)
                faultRepo.update(
                    FaultEntity(
                        id = existingId,
                        equipmentId = equipmentId!!,
                        description = description.trim(),
                        priority = priority,
                        status = status,
                        reportedAt = old?.reportedAt ?: System.currentTimeMillis(),
                        reportedBy = old?.reportedBy ?: reportedBy,
                        assignedTo = old?.assignedTo
                    )
                )
            }
            onSaved()
        }
    }

    companion object {
        fun factory(
            faultRepo: FaultRepository,
            equipmentRepo: EquipmentRepository,
            session: SessionManager
        ): ViewModelProvider.Factory = viewModelFactory {
            initializer { FaultEditViewModel(faultRepo, equipmentRepo, session) }
        }
    }
}
'@

Write-Utf8File (Join-Path $java "ui\viewmodel\EquipmentViewModel.kt") @'
package ru.college.app.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch
import ru.college.app.data.local.db.entities.EquipmentEntity
import ru.college.app.data.repository.EquipmentRepository

class EquipmentViewModel(private val repo: EquipmentRepository) : ViewModel() {

    val equipmentFlow: Flow<List<EquipmentEntity>> = repo.getAllFlow()

    fun add(name: String, model: String, workshop: String) {
        viewModelScope.launch {
            repo.insert(
                EquipmentEntity(
                    name = name.trim(),
                    model = model.trim(),
                    workshop = workshop.trim(),
                    commissionedAt = System.currentTimeMillis()
                )
            )
        }
    }

    companion object {
        fun factory(repo: EquipmentRepository): ViewModelProvider.Factory = viewModelFactory {
            initializer { EquipmentViewModel(repo) }
        }
    }
}
'@

Write-Host ""
Write-Host "=== 12. Screens (UI) ==="

Write-Utf8File (Join-Path $java "ui\screens\LoginScreen.kt") @'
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
'@

Write-Utf8File (Join-Path $java "ui\screens\RegisterScreen.kt") @'
package ru.college.app.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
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

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RegisterScreen(
    onSuccess: () -> Unit,
    onBack: () -> Unit
) {
    val app = LocalContext.current.applicationContext as App
    val vm: AuthViewModel = viewModel(factory = AuthViewModel.factory(app.userRepository))

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.register_title)) },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = stringResource(R.string.common_back))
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
                onValueChange = { vm.email = it; vm.errorRes = null },
                label = { Text(stringResource(R.string.login_email)) },
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
                modifier = Modifier.fillMaxWidth()
            )

            Spacer(Modifier.height(12.dp))

            OutlinedTextField(
                value = vm.password,
                onValueChange = { vm.password = it; vm.errorRes = null },
                label = { Text(stringResource(R.string.login_password)) },
                visualTransformation = PasswordVisualTransformation(),
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
                modifier = Modifier.fillMaxWidth()
            )

            Spacer(Modifier.height(12.dp))

            OutlinedTextField(
                value = vm.confirmPassword,
                onValueChange = { vm.confirmPassword = it; vm.errorRes = null },
                label = { Text(stringResource(R.string.register_confirm_password)) },
                visualTransformation = PasswordVisualTransformation(),
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
                modifier = Modifier.fillMaxWidth()
            )

            vm.errorRes?.let {
                Spacer(Modifier.height(8.dp))
                Text(stringResource(it), color = MaterialTheme.colorScheme.error)
            }

            Spacer(Modifier.height(20.dp))

            Button(
                onClick = { vm.register { email -> app.sessionManager.saveUser(email); onSuccess() } },
                enabled = !vm.isLoading,
                modifier = Modifier.fillMaxWidth()
            ) {
                if (vm.isLoading) CircularProgressIndicator(Modifier.size(20.dp), strokeWidth = 2.dp)
                else Text(stringResource(R.string.register_button))
            }
        }
    }
}
'@

Write-Utf8File (Join-Path $java "ui\screens\MainScreen.kt") @'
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
            FilterRow(selected = vm.filter, onSelect = { vm.filter = it })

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
'@

Write-Utf8File (Join-Path $java "ui\screens\EquipmentScreen.kt") @'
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
'@

Write-Utf8File (Join-Path $java "ui\screens\FaultDetailScreen.kt") @'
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
'@

Write-Utf8File (Join-Path $java "ui\screens\FaultEditScreen.kt") @'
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
'@

Write-Host ""
Write-Host "============================================="
Write-Host " Все файлы созданы успешно!"
Write-Host "============================================="
Write-Host ""
Write-Host "Дальнейшие шаги:"
Write-Host "  1. Откройте проект Kursach в Android Studio."
Write-Host "  2. File -> Sync Project with Gradle Files (или нажмите Sync)."
Write-Host "  3. Если попросит — нажмите 'Migrate' для перевода на KSP."
Write-Host "  4. Run ▶ на эмуляторе (minSdk 24+)."
Write-Host ""
Write-Host "Демо-учётка: admin@college.ru / 123456"
Write-Host "Кнопка смены языка (иконка 🌐 Language) — в TopAppBar"
Write-Host "экранов входа и списка неисправностей."