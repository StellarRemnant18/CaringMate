
package com.example.carelder

import android.content.Intent
import android.util.Log
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.HealthConnectFeatures
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.aggregate.AggregateMetric
import androidx.health.connect.client.feature.ExperimentalMindfulnessSessionApi
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ActiveCaloriesBurnedRecord
import androidx.health.connect.client.records.BloodPressureRecord
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.MindfulnessSessionRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.request.AggregateGroupByPeriodRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import androidx.lifecycle.lifecycleScope
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.Period
import java.time.ZoneId
import kotlinx.coroutines.launch

@OptIn(ExperimentalMindfulnessSessionApi::class)
class MainActivity : FlutterFragmentActivity() {

    private val channelName = "caringmate/health_connect"
    private var pendingPermissionResult: MethodChannel.Result? = null

private val requestPermissionLauncher =
    registerForActivityResult(
        PermissionController.createRequestPermissionResultContract()
    ) { grantedPermissions ->

        val pendingResult = pendingPermissionResult
        pendingPermissionResult = null

        if (pendingResult != null) {
            try {
                pendingResult.success(
                    permissionStatus(
                        getHealthConnectClient(),
                        grantedPermissions
                    )
                )
            } catch (e: Exception) {
                pendingResult.error(
                    "PERMISSION_RESULT_FAILED",
                    e.message ?: "Could not process permission results.",
                    e.stackTraceToString()
                )
            }
        } else {
            Log.w(
                "CaringMateHealth",
                "Permission result received with null pendingPermissionResult."
            )
        }
    }

    private val stepsPermission =
        HealthPermission.getReadPermission(StepsRecord::class)

    private val heartRatePermission =
        HealthPermission.getReadPermission(HeartRateRecord::class)

    private val distancePermission =
        HealthPermission.getReadPermission(DistanceRecord::class)

    private val caloriesPermission =
        HealthPermission.getReadPermission(ActiveCaloriesBurnedRecord::class)

    private val sleepPermission =
        HealthPermission.getReadPermission(SleepSessionRecord::class)

    private val mindfulnessPermission =
        HealthPermission.getReadPermission(MindfulnessSessionRecord::class)

    private val bloodPressurePermission =
        HealthPermission.getReadPermission(BloodPressureRecord::class)

    private fun getHealthConnectClient(): HealthConnectClient {
        return HealthConnectClient.getOrCreate(this)
    }

    private fun isMindfulnessSupported(client: HealthConnectClient): Boolean =
        client.features.getFeatureStatus(
            HealthConnectFeatures.FEATURE_MINDFULNESS_SESSION
        ) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE

    private fun requestedPermissions(
        client: HealthConnectClient
    ): Set<String> = buildSet {
        add(stepsPermission)
        add(heartRatePermission)
        add(distancePermission)
        add(caloriesPermission)
        add(sleepPermission)
        add(bloodPressurePermission)
        if (isMindfulnessSupported(client)) add(mindfulnessPermission)
    }

    private fun permissionStatus(
        client: HealthConnectClient,
        granted: Set<String>
    ): Map<String, Boolean> {
        val mindfulnessSupported = isMindfulnessSupported(client)
        return mapOf(
            "steps" to granted.contains(stepsPermission),
            "heartRate" to granted.contains(heartRatePermission),
            "distance" to granted.contains(distancePermission),
            "activeCalories" to granted.contains(caloriesPermission),
            "sleep" to granted.contains(sleepPermission),
            "mindfulness" to
                (mindfulnessSupported && granted.contains(mindfulnessPermission)),
            "mindfulnessSupported" to mindfulnessSupported,
            "bloodPressure" to granted.contains(bloodPressurePermission)
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "checkAvailability" -> {
                    val status = HealthConnectClient.getSdkStatus(this)

                    val response = when (status) {
                        HealthConnectClient.SDK_AVAILABLE -> "available"
                        HealthConnectClient.SDK_UNAVAILABLE -> "unavailable"
                        HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED ->
                            "update_required"
                        else -> "unknown"
                    }

                    result.success(response)
                }

                "requestPermissions" -> {
    val status = HealthConnectClient.getSdkStatus(this)

    if (status != HealthConnectClient.SDK_AVAILABLE) {
        result.error(
            "HEALTH_CONNECT_UNAVAILABLE",
            "Health Connect is unavailable or requires an update.",
            null
        )
    } else if (pendingPermissionResult != null) {
        result.error(
            "REQUEST_IN_PROGRESS",
            "A permission request is already running.",
            null
        )
    } else {
        try {
            pendingPermissionResult = result

            requestPermissionLauncher.launch(
                requestedPermissions(getHealthConnectClient())
            )

        } catch (e: Exception) {
            pendingPermissionResult = null

            result.error(
                "PERMISSION_REQUEST_FAILED",
                e.message ?: "Could not launch Health Connect permissions.",
                null
            )
        }
    }
}

                "getGrantedPermissions" -> {
                    if (!isHealthConnectAvailable()) {
                        result.error(
                            "HEALTH_CONNECT_UNAVAILABLE",
                            "Health Connect is unavailable.",
                            null
                        )
                    } else {
                        lifecycleScope.launch {
                            try {
                                val granted = getHealthConnectClient()
                                    .permissionController
                                    .getGrantedPermissions()

                                result.success(
                                    permissionStatus(
                                        getHealthConnectClient(),
                                        granted
                                    )
                                )
                            } catch (e: Exception) {
                                result.error(
                                    "PERMISSION_CHECK_FAILED",
                                    e.message ?: "Could not check permissions.",
                                    null
                                )
                            }
                        }
                    }
                }

                "readHealthData" -> {
                    if (!isHealthConnectAvailable()) {
                        result.error(
                            "HEALTH_CONNECT_UNAVAILABLE",
                            "Health Connect is unavailable.",
                            null
                        )
                    } else {
                        lifecycleScope.launch {
                            try {
                                val client = getHealthConnectClient()

                                val granted = client.permissionController
                                    .getGrantedPermissions()

                                val startMillis =
                                    call.argument<Number>("startTimeMillis")?.toLong()

                                val endMillis =
                                    call.argument<Number>("endTimeMillis")?.toLong()

                                val zone = ZoneId.systemDefault()

                                val startTime = startMillis?.let {
                                    Instant.ofEpochMilli(it)
                                } ?: LocalDate.now(zone)
                                    .atStartOfDay(zone)
                                    .toInstant()

                                val endTime = endMillis?.let {
                                    Instant.ofEpochMilli(it)
                                } ?: Instant.now()

                                if (!startTime.isBefore(endTime)) {
                                    result.error(
                                        "INVALID_TIME_RANGE",
                                        "The start time must be earlier than the end time.",
                                        null
                                    )
                                    return@launch
                                }

                                val metrics = mutableSetOf<AggregateMetric<*>>()
                                if (granted.contains(stepsPermission)) {
                                    metrics.add(StepsRecord.COUNT_TOTAL)
                                }
                                if (granted.contains(heartRatePermission)) {
                                    metrics.add(HeartRateRecord.BPM_AVG)
                                }
                                if (granted.contains(distancePermission)) {
                                    metrics.add(DistanceRecord.DISTANCE_TOTAL)
                                }
                                if (granted.contains(caloriesPermission)) {
                                    metrics.add(
                                        ActiveCaloriesBurnedRecord.ACTIVE_CALORIES_TOTAL
                                    )
                                }
                                if (granted.contains(sleepPermission)) {
                                    metrics.add(SleepSessionRecord.SLEEP_DURATION_TOTAL)
                                }
                                val mindfulnessSupported =
                                    isMindfulnessSupported(client)
                                if (granted.contains(bloodPressurePermission)) {
                                    metrics.add(BloodPressureRecord.SYSTOLIC_AVG)
                                    metrics.add(BloodPressureRecord.DIASTOLIC_AVG)
                                }

                                val dailyByDate = linkedMapOf<String, MutableMap<String, Any?>>()
                                if (metrics.isNotEmpty()) {
                                    client.aggregateGroupByPeriod(
                                        AggregateGroupByPeriodRequest(
                                            metrics = metrics,
                                            timeRangeFilter =
    TimeRangeFilter.between(
        startTime.atZone(zone).toLocalDateTime(),
        endTime.atZone(zone).toLocalDateTime()
    ),
                                            timeRangeSlicer = Period.ofDays(1)
                                        )
                                    ).forEach { bucket ->
                                        val values = bucket.result
                                        val dateKey = bucket.startTime
                                            .toLocalDate()
                                            .toString()
                                        dailyByDate[dateKey] = mutableMapOf<String, Any?>(
                                            "date" to dateKey,
                                            "steps" to
                                                values[StepsRecord.COUNT_TOTAL],
                                            "heartRateBpm" to
                                                values[HeartRateRecord.BPM_AVG],
                                            "distanceMeters" to
                                                values[DistanceRecord.DISTANCE_TOTAL]
                                                    ?.inMeters,
                                            "activeCaloriesKcal" to
                                                values[ActiveCaloriesBurnedRecord.ACTIVE_CALORIES_TOTAL]
                                                    ?.inKilocalories,
                                            "sleepMinutes" to
                                                values[SleepSessionRecord.SLEEP_DURATION_TOTAL]
                                                    ?.toMinutes(),
                                            "mindfulnessMinutes" to null,
                                            "systolicMmHg" to
                                                values[BloodPressureRecord.SYSTOLIC_AVG]
                                                    ?.inMillimetersOfMercury,
                                            "diastolicMmHg" to
                                                values[BloodPressureRecord.DIASTOLIC_AVG]
                                                    ?.inMillimetersOfMercury
                                        )
                                    }
                                }

                                if (mindfulnessSupported &&
                                    granted.contains(mindfulnessPermission)
                                ) {
                                    try {
                                        var mindfulnessPageToken: String? = null
                                        do {
                                            val response = client.readRecords(
                                                ReadRecordsRequest(
                                                    recordType = MindfulnessSessionRecord::class,
                                                    timeRangeFilter = TimeRangeFilter.between(
                                                        startTime,
                                                        endTime
                                                    ),
                                                    pageToken = mindfulnessPageToken
                                                )
                                            )
                                            for (record in response.records) {
                                                val clippedStart = maxOf(record.startTime, startTime)
                                                val clippedEnd = minOf(record.endTime, endTime)
                                                if (!clippedStart.isBefore(clippedEnd)) continue
                                                val minutes = Duration.between(
                                                    clippedStart,
                                                    clippedEnd
                                                ).toMinutes()
                                                if (minutes <= 0) continue
                                                val dateKey = record.startTime
                                                    .atZone(zone)
                                                    .toLocalDate()
                                                    .toString()
                                                val dayMap = dailyByDate.getOrPut(dateKey) {
                                                    mutableMapOf("date" to dateKey)
                                                }
                                                val existing =
                                                    (dayMap["mindfulnessMinutes"] as? Number)?.toLong() ?: 0L
                                                dayMap["mindfulnessMinutes"] = existing + minutes
                                            }
                                            mindfulnessPageToken = response.pageToken
                                        } while (!mindfulnessPageToken.isNullOrEmpty())
                                    } catch (e: Exception) {
                                        Log.w(
                                            "CaringMateHealth",
                                            "Mindfulness read skipped: ${e.message}",
                                            e
                                        )
                                    }
                                }

                                val dailyData = dailyByDate.values
                                    .sortedBy { it["date"] as String }

                                val today = LocalDate.now(zone).toString()
                                val todayData = dailyData.firstOrNull {
                                    it["date"] == today
                                }
                                val hasAnyAggregatedData = dailyData.any { day ->
                                    day.values.any { value -> value != null && value != day["date"] }
                                }
                                Log.d(
    "CaringMateHealth",
    "Health Connect diagnostics: " +
        "range=${startTime.atZone(zone).toLocalDateTime()}..${endTime.atZone(zone).toLocalDateTime()}, " +
        "grantedPermissions=${granted.size}, " +
        "requestedMetrics=${metrics.size}, " +
        "dailyBuckets=${dailyData.size}, " +
        "hasAggregatedData=$hasAnyAggregatedData, " +
        "todaySteps=${todayData?.get("steps")}, " +
        "todayDistance=${todayData?.get("distanceMeters")}, " +
        "bucketDates=${dailyData.mapNotNull { it["date"] }}"
)

                                var latestHeartRate: Long? = null
                                var latestHeartRateTime: Long? = null

                                if (granted.contains(heartRatePermission) &&
    startTime.isBefore(endTime)
) {
                                    var pageToken: String? = null

                                    do {
                                        val response = client.readRecords(
                                            ReadRecordsRequest(
                                                recordType = HeartRateRecord::class,
                                                timeRangeFilter =
                                                    TimeRangeFilter.between(
    startTime,
    endTime
),
                                                pageToken = pageToken
                                            )
                                        )

                                        for (record in response.records) {
                                            for (sample in record.samples) {
                                                val sampleTime =
                                                    sample.time.toEpochMilli()

                                                if (latestHeartRateTime == null ||
                                                    sampleTime > latestHeartRateTime!!
                                                ) {
                                                    latestHeartRate =
                                                        sample.beatsPerMinute

                                                    latestHeartRateTime =
                                                        sampleTime
                                                }
                                            }
                                        }

                                        pageToken = response.pageToken
                                    } while (!pageToken.isNullOrEmpty())
                                }

                                result.success(
                                    permissionStatus(client, granted) + mapOf<String, Any?>(
                                        "steps" to todayData?.get("steps"),
                                        "stepsDataAvailable" to (todayData?.get("steps") != null),
                                        "heartRateBpm" to latestHeartRate,
                                        "heartRateTimeMillis" to latestHeartRateTime,
                                        "distanceMeters" to
                                            todayData?.get("distanceMeters"),
                                        "activeCaloriesKcal" to
                                            todayData?.get("activeCaloriesKcal"),
                                        "sleepMinutes" to
                                            todayData?.get("sleepMinutes"),
                                        "mindfulnessMinutes" to
                                            todayData?.get("mindfulnessMinutes"),
                                        "systolicMmHg" to
                                            todayData?.get("systolicMmHg"),
                                        "diastolicMmHg" to
                                            todayData?.get("diastolicMmHg"),
                                        "dailyData" to dailyData,
                                        "dailyBucketCount" to dailyData.size,
                                        "hasAnyAggregatedData" to hasAnyAggregatedData,
                                    )
                                )
                            } catch (e: SecurityException) {
                                result.error(
                                    "HEALTH_PERMISSION_DENIED",
                                    "Health Connect permission is missing or was revoked.",
                                    mapOf(
                                        "exceptionType" to e.javaClass.simpleName,
                                        "message" to (e.message ?: "No additional details")
                                    )
                                )
                            } catch (e: Exception) {
                                result.error(
                                    "HEALTH_DATA_READ_FAILED",
                                    e.message ?: "Could not read health records.",
                                    mapOf(
                                        "exceptionType" to e.javaClass.simpleName,
                                        "message" to (e.message ?: "No additional details")
                                    )
                                )
                            }
                        }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun isHealthConnectAvailable(): Boolean {
        return HealthConnectClient.getSdkStatus(this) ==
            HealthConnectClient.SDK_AVAILABLE
    }
}
