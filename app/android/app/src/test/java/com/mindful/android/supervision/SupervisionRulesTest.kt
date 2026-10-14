package com.mindful.android.supervision

import org.junit.Assert.*
import org.junit.Test

class SupervisionRulesTest {
    private fun rule(
        kind: String = "task", enabled: Boolean = true, starts: Long = 100, ends: Long = 200,
        packageName: String = "", cooldown: Int = 10,
    ) = SupervisionRules.Rule("r1", "标题", kind, packageName, starts, ends, enabled, cooldown)

    @Test fun windowIsStartInclusiveAndEndExclusive() {
        val r = rule()
        assertFalse(SupervisionRules.isActive(r, 99))
        assertTrue(SupervisionRules.isActive(r, 100))
        assertTrue(SupervisionRules.isActive(r, 199))
        assertFalse(SupervisionRules.isActive(r, 200))
    }

    @Test fun disabledAndExpiredRulesNeverMatch() {
        assertFalse(SupervisionRules.isActive(rule(enabled = false), 150))
        assertFalse(SupervisionRules.isActive(rule(), 200))
    }

    @Test fun avoidAppRequiresKnownExactPackage() {
        val r = rule(kind = "avoidApp", packageName = "org.example.app")
        assertFalse(SupervisionRules.matchesAvoidApp(r, 150, null))
        assertFalse(SupervisionRules.matchesAvoidApp(r, 150, ""))
        assertFalse(SupervisionRules.matchesAvoidApp(r, 150, "org.example.other"))
        assertTrue(SupervisionRules.matchesAvoidApp(r, 150, "org.example.app"))
    }

    @Test fun ruleModificationChangesDeduplicationFingerprint() {
        val original = rule(kind = "avoidApp", packageName = "org.example.app")
        assertNotEquals(original.fingerprint(), original.copy(cooldownMinutes = 11).fingerprint())
        assertNotEquals(original.fingerprint(), original.copy(title = "新标题").fingerprint())
    }

    @Test fun avoidAppCooldownBlocksUntilThresholdAndRuleChangesResetIt() {
        val r = rule(kind = "avoidApp", packageName = "org.example.app", cooldown = 10,
            starts = 0, ends = Long.MAX_VALUE)
        assertFalse(SupervisionRules.shouldAlertAvoidApp(r, 699_999, "org.example.app", 100_000))
        assertTrue(SupervisionRules.shouldAlertAvoidApp(r, 700_000, "org.example.app", 100_000))
        assertFalse(SupervisionRules.shouldAlertAvoidApp(r, 700_000, "org.example.other", 100_000))
        assertTrue(SupervisionRules.shouldAlertAvoidApp(r.copy(cooldownMinutes = 11), 700_000,
            "org.example.app", null))
    }

    @Test fun invalidInputRejectsTheWholeList() {
        val valid = mapOf<String, Any>("id" to "one", "title" to "task", "kind" to "task",
            "packageName" to "", "startsAtMs" to 1L, "endsAtMs" to 2L, "enabled" to true,
            "cooldownMinutes" to 10)
        val invalid = valid.toMutableMap().apply { put("kind", "unknown") }
        assertThrows(IllegalArgumentException::class.java) {
            SupervisionRules.parseRules(listOf(valid, invalid))
        }
        assertThrows(IllegalArgumentException::class.java) {
            SupervisionRules.parseRules(listOf(valid, valid))
        }
    }

    @Test fun malformedTypesAndRangesAreRejected() {
        val base = mapOf<String, Any>("id" to "one", "title" to "task", "kind" to "task",
            "packageName" to "", "startsAtMs" to 1L, "endsAtMs" to 2L, "enabled" to true,
            "cooldownMinutes" to 10)
        assertThrows(IllegalArgumentException::class.java) {
            SupervisionRules.parseRules(listOf(base + ("startsAtMs" to 2L)))
        }
        assertThrows(IllegalArgumentException::class.java) {
            SupervisionRules.parseRules(listOf(base + ("title" to 9)))
        }
        assertThrows(IllegalArgumentException::class.java) {
            SupervisionRules.parseRules(listOf(base + ("cooldownMinutes" to 1441)))
        }
    }
}
