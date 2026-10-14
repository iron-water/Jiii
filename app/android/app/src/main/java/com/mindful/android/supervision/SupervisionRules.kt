package com.mindful.android.supervision

/** Pure validation and rule matching shared by the bridge and background service. */
internal object SupervisionRules {
    data class Rule(
        val id: String,
        val title: String,
        val kind: String,
        val packageName: String,
        val startsAtMs: Long,
        val endsAtMs: Long,
        val enabled: Boolean,
        val cooldownMinutes: Int,
    ) {
        fun fingerprint(): String = listOf(
            title, kind, packageName, startsAtMs, endsAtMs, enabled, cooldownMinutes
        ).joinToString("\u001f")
    }

    data class Event(
        val id: String,
        val ruleId: String,
        val atMs: Long,
        val title: String,
        val message: String,
        val packageName: String,
    )

    fun parseRules(value: Any?): List<Rule> {
        require(value is List<*>) { "rules must be a list" }
        require(value.size <= 50) { "at most 50 rules are allowed" }
        val parsed = value.mapIndexed { index, item ->
            require(item is Map<*, *>) { "rule[$index] must be a map" }
            require(item.keys.all { it is String } && item.keys.all {
                it in setOf("id", "title", "kind", "packageName", "startsAtMs", "endsAtMs", "enabled", "cooldownMinutes")
            }) { "rule[$index] contains unknown fields" }
            fun string(key: String): String = item[key] as? String
                ?: throw IllegalArgumentException("rule[$index].$key must be a string")
            fun bool(key: String): Boolean = item[key] as? Boolean
                ?: throw IllegalArgumentException("rule[$index].$key must be a boolean")
            fun integer(key: String): Long {
                val number = item[key]
                return when (number) {
                    is Byte -> number.toLong()
                    is Short -> number.toLong()
                    is Int -> number.toLong()
                    is Long -> number
                    else -> throw IllegalArgumentException("rule[$index].$key must be an integer")
                }
            }
            val id = string("id")
            val title = string("title").trim()
            val kind = string("kind")
            val packageName = string("packageName")
            val starts = integer("startsAtMs")
            val ends = integer("endsAtMs")
            val enabled = bool("enabled")
            val cooldown = if (item.containsKey("cooldownMinutes")) integer("cooldownMinutes") else 10L
            require(id.isNotBlank() && id.length <= 80) { "rule[$index].id is invalid" }
            require(title.isNotEmpty() && title.length <= 120) { "rule[$index].title is invalid" }
            require(kind == "task" || kind == "avoidApp") { "rule[$index].kind is invalid" }
            require(kind != "avoidApp" || packageName.isNotBlank()) { "rule[$index].packageName is required" }
            require(kind != "task" || packageName.isEmpty()) { "task packageName must be empty" }
            require(starts >= 0 && ends > starts) { "rule[$index] time range is invalid" }
            require(cooldown in 1..1440) { "rule[$index].cooldownMinutes is invalid" }
            Rule(id, title, kind, packageName, starts, ends, enabled, cooldown.toInt())
        }
        require(parsed.map { it.id }.toSet().size == parsed.size) { "rule ids must be unique" }
        return parsed
    }

    fun isActive(rule: Rule, nowMs: Long): Boolean =
        rule.enabled && nowMs >= rule.startsAtMs && nowMs < rule.endsAtMs

    fun matchesAvoidApp(rule: Rule, nowMs: Long, observedPackage: String?): Boolean =
        rule.kind == "avoidApp" && isActive(rule, nowMs) &&
            !observedPackage.isNullOrBlank() && observedPackage == rule.packageName

    fun shouldAlertAvoidApp(
        rule: Rule,
        nowMs: Long,
        observedPackage: String?,
        lastAlertAtMs: Long?,
    ): Boolean = matchesAvoidApp(rule, nowMs, observedPackage) &&
        (lastAlertAtMs == null || nowMs - lastAlertAtMs >= rule.cooldownMinutes * 60_000L)
}
