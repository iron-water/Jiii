package com.mindful.android.services.accessibility

import com.mindful.android.AppConstants.FACEBOOK_PACKAGE
import com.mindful.android.AppConstants.INSTAGRAM_PACKAGE
import com.mindful.android.AppConstants.REDDIT_PACKAGE
import com.mindful.android.AppConstants.SNAPCHAT_PACKAGE
import com.mindful.android.AppConstants.YOUTUBE_PACKAGE
import com.mindful.android.enums.PlatformFeatures

/**
 * Central, read-only registry of the wiring metadata for every existing
 * short-form content feature.
 *
 * It is keyed by [PlatformFeatures] and must cover every enum entry, so a newly
 * added feature cannot silently ship without an official package name, a session
 * gap duration or its existing URL markers.
 *
 * Known limitation carried over from the previous implementation:
 * [PlatformMetadata.urlMarkers] are matched with plain `contains` (not a proper
 * host check), so crafted URLs containing these substrings can also match.
 * That pre-existing behaviour is preserved on purpose and must not be treated as
 * correct domain matching.
 */
internal object ShortsPlatformRegistry {

    /**
     * Wiring metadata for a single short-form content feature.
     *
     * @param packageName official application package handled by
     *   [ShortsPlatformManager] (YouTube unofficial clients resolve to the
     *   official package before lookup).
     * @param maxSessionGapMs maximum gap between two block events that is still
     *   counted as the same short-content session (matches the previous
     *   `maxAllowedDuration` table).
     * @param urlMarkers existing browser URL `contains` markers; empty for
     *   features with no browser support (currently Reddit).
     */
    internal data class PlatformMetadata(
        val packageName: String,
        val maxSessionGapMs: Long,
        val urlMarkers: List<String>,
    )

    private val metadata: Map<PlatformFeatures, PlatformMetadata> = mapOf(
        PlatformFeatures.INSTAGRAM_REELS to PlatformMetadata(
            packageName = INSTAGRAM_PACKAGE,
            maxSessionGapMs = 90 * 1000L,
            urlMarkers = listOf("instagram.com/reels/", "m.instagram.com/reels/"),
        ),
        PlatformFeatures.INSTAGRAM_EXPLORE to PlatformMetadata(
            packageName = INSTAGRAM_PACKAGE,
            maxSessionGapMs = 90 * 1000L,
            urlMarkers = listOf("instagram.com/explore/", "m.instagram.com/explore/"),
        ),
        PlatformFeatures.SNAPCHAT_SPOTLIGHT to PlatformMetadata(
            packageName = SNAPCHAT_PACKAGE,
            maxSessionGapMs = 60 * 1000L,
            urlMarkers = listOf(
                "snapchat.com/spotlight/",
                "m.snapchat.com/spotlight/",
                "web.snapchat.com/spotlight/",
            ),
        ),
        PlatformFeatures.SNAPCHAT_DISCOVER to PlatformMetadata(
            packageName = SNAPCHAT_PACKAGE,
            maxSessionGapMs = 60 * 1000L,
            urlMarkers = listOf(
                "snapchat.com/discover/",
                "m.snapchat.com/discover/",
                "web.snapchat.com/discover/",
            ),
        ),
        PlatformFeatures.FACEBOOK_REELS to PlatformMetadata(
            packageName = FACEBOOK_PACKAGE,
            maxSessionGapMs = 90 * 1000L,
            urlMarkers = listOf("facebook.com/reel/", "m.facebook.com/reel/"),
        ),
        PlatformFeatures.REDDIT_SHORTS to PlatformMetadata(
            packageName = REDDIT_PACKAGE,
            maxSessionGapMs = 60 * 1000L,
            // Reddit has no browser URL support; keep the marker list empty.
            urlMarkers = emptyList(),
        ),
        PlatformFeatures.YOUTUBE_SHORTS to PlatformMetadata(
            packageName = YOUTUBE_PACKAGE,
            maxSessionGapMs = 3 * 60 * 1000L,
            urlMarkers = listOf("youtube.com/shorts/", "m.youtube.com/shorts/"),
        ),
    )

    init {
        // A feature missing from this table must fail loudly instead of being
        // silently unwired at runtime.
        require(metadata.keys == PlatformFeatures.entries.toSet()) {
            "ShortsPlatformRegistry must cover every PlatformFeatures entry"
        }
        require(metadata.values.all { it.maxSessionGapMs > 0 }) {
            "ShortsPlatformRegistry session gaps must be positive"
        }
    }

    /**
     * Read-only view of every feature's wiring metadata.
     */
    internal val allMetadata: Map<PlatformFeatures, PlatformMetadata>
        get() = metadata

    /**
     * @return the official package wired to [feature], or null when the feature
     *   is not registered (cannot happen while the coverage invariant holds).
     */
    internal fun packageFor(feature: PlatformFeatures): String? =
        metadata[feature]?.packageName

    /**
     * @return the session gap wired to [packageName], or null for packages that
     *   are not an official shorts platform package.
     */
    internal fun maxSessionGapForPackage(packageName: String): Long? =
        metadata.values.firstOrNull { it.packageName == packageName }?.maxSessionGapMs

    /**
     * Keeps the previous `contains`-based URL matching semantics for [feature].
     */
    internal fun matchesExistingUrl(feature: PlatformFeatures, url: String): Boolean {
        val markers = metadata[feature]?.urlMarkers ?: return false
        for (marker in markers) {
            if (url.contains(marker)) return true
        }
        return false
    }
}
