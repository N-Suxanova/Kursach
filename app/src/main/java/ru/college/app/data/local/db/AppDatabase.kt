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