package com.mindful.android.supervision

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

/** Single persisted source of truth. Every update is one synchronous preferences commit. */
internal class SupervisionStore(context: Context) {
    private val prefs = context.applicationContext.getSharedPreferences("jiii_supervision_v1", Context.MODE_PRIVATE)

    @Synchronized fun enabled() = prefs.getBoolean("enabled", false)
    @Synchronized fun setEnabled(value: Boolean) { check(prefs.edit().putBoolean("enabled", value).commit()) }

    @Synchronized fun rules(): List<SupervisionRules.Rule> = readRules()

    @Synchronized fun saveRules(rules: List<SupervisionRules.Rule>) {
        val old = readRules().associateBy { it.id }
        val newIds = rules.map { it.id }.toSet()
        val state = stateObject()
        val states = state.optJSONObject("rules") ?: JSONObject()
        rules.forEach { rule ->
            if (old[rule.id]?.fingerprint() != rule.fingerprint()) states.remove(rule.id)
        }
        states.keys().asSequence().toList().filter { it !in newIds }.forEach(states::remove)
        state.put("rules", states)
        val rulesJson = JSONArray().apply { rules.forEach { put(ruleJson(it)) } }
        check(prefs.edit().putString("rules", rulesJson.toString()).putString("state", state.toString()).commit())
    }

    @Synchronized fun events(): List<SupervisionRules.Event> {
        val array = try { JSONArray(prefs.getString("events", "[]")) } catch (_: Exception) { JSONArray() }
        return (0 until array.length()).mapNotNull { index ->
            runCatching { eventFromJson(array.getJSONObject(index)) }.getOrNull()
        }
    }

    @Synchronized fun lastAlert(rule: SupervisionRules.Rule): Long? {
        val obj = stateObject().optJSONObject("rules")?.optJSONObject(rule.id) ?: return null
        if (obj.optString("fingerprint") != rule.fingerprint()) return null
        return if (obj.has("lastAlert")) obj.optLong("lastAlert") else null
    }

    @Synchronized fun markTaskSent(rule: SupervisionRules.Rule) {
        val state = stateObject(); val states = state.optJSONObject("rules") ?: JSONObject().also { state.put("rules", it) }
        states.put(rule.id, JSONObject().put("fingerprint", rule.fingerprint()).put("taskSent", true))
        check(prefs.edit().putString("state", state.toString()).commit())
    }

    @Synchronized fun taskWasSent(rule: SupervisionRules.Rule): Boolean {
        val obj = stateObject().optJSONObject("rules")?.optJSONObject(rule.id) ?: return false
        return obj.optString("fingerprint") == rule.fingerprint() && obj.optBoolean("taskSent")
    }

    @Synchronized fun recordAlert(rule: SupervisionRules.Rule, event: SupervisionRules.Event) {
        val state = stateObject(); val states = state.optJSONObject("rules") ?: JSONObject().also { state.put("rules", it) }
        states.put(rule.id, JSONObject().put("fingerprint", rule.fingerprint()).put("lastAlert", event.atMs)
            .put("taskSent", rule.kind == "task" || taskWasSent(rule)))
        val all = JSONArray().apply {
            put(eventJson(event))
            events().take(99).forEach { put(eventJson(it)) }
        }
        check(prefs.edit().putString("state", state.toString()).putString("events", all.toString()).commit())
    }

    private fun stateObject() = try { JSONObject(prefs.getString("state", "{}")) } catch (_: Exception) { JSONObject() }
    private fun readRules(): List<SupervisionRules.Rule> = try {
        val array = JSONArray(prefs.getString("rules", "[]"))
        (0 until array.length()).map { ruleFromJson(array.getJSONObject(it)) }
    } catch (_: Exception) { emptyList() }

    private fun ruleJson(r: SupervisionRules.Rule) = JSONObject().put("id", r.id).put("title", r.title)
        .put("kind", r.kind).put("packageName", r.packageName).put("startsAtMs", r.startsAtMs)
        .put("endsAtMs", r.endsAtMs).put("enabled", r.enabled).put("cooldownMinutes", r.cooldownMinutes)
    private fun ruleFromJson(o: JSONObject) = SupervisionRules.Rule(o.getString("id"), o.getString("title"),
        o.getString("kind"), o.getString("packageName"), o.getLong("startsAtMs"), o.getLong("endsAtMs"),
        o.getBoolean("enabled"), o.getInt("cooldownMinutes"))
    private fun eventJson(e: SupervisionRules.Event) = JSONObject().put("id", e.id).put("ruleId", e.ruleId)
        .put("atMs", e.atMs).put("title", e.title).put("message", e.message).put("packageName", e.packageName)
    private fun eventFromJson(o: JSONObject) = SupervisionRules.Event(o.getString("id"), o.getString("ruleId"),
        o.getLong("atMs"), o.getString("title"), o.getString("message"), o.optString("packageName"))

    companion object {
        fun newEvent(rule: SupervisionRules.Rule, now: Long, packageName: String?) = SupervisionRules.Event(
            UUID.randomUUID().toString(), rule.id, now, rule.title,
            if (rule.kind == "task") "请完成：${rule.title}" else "你正在使用设定的提醒应用：${rule.title}",
            packageName.orEmpty(),
        )
    }
}
