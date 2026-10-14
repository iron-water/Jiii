package com.mindful.android.services.accessibility

import com.mindful.android.enums.PlatformFeatures
import org.junit.Assert.*
import org.junit.Test

/**
 * Pure metadata checks for [ShortsPlatformRegistry]: the point of the refactor
 * is that a newly added [PlatformFeatures] cannot silently ship without its
 * package name, session gap, and URL markers being wired.
 */
class ShortsPlatformRegistryTest {

    @Test
    fun everyFeatureIsRegisteredWithPackageAndPositiveGap() {
        for (feature in PlatformFeatures.entries) {
            val packageName = ShortsPlatformRegistry.packageFor(feature)
            assertNotNull("missing package mapping for $feature", packageName)
            assertTrue("blank package for $feature", packageName!!.isNotBlank())

            val gap = ShortsPlatformRegistry.maxSessionGapForPackage(packageName)
            assertNotNull("missing session gap for $feature", gap)
            assertTrue("non-positive session gap for $feature", gap!! > 0)
        }
    }

    @Test
    fun sessionGapsMatchOriginalConstants() {
        val expected = mapOf(
            "com.instagram.android" to 90_000L,
            "com.snapchat.android" to 60_000L,
            "com.facebook.katana" to 90_000L,
            "com.reddit.frontpage" to 60_000L,
            "com.google.android.youtube" to 180_000L,
        )
        expected.forEach { (pkg, gap) ->
            assertEquals(gap, ShortsPlatformRegistry.maxSessionGapForPackage(pkg))
        }
    }

    @Test
    fun unknownPackageHasNoSessionGap() {
        assertNull(ShortsPlatformRegistry.maxSessionGapForPackage("com.example.unknown"))
        assertNull(ShortsPlatformRegistry.maxSessionGapForPackage(""))
        // Unofficial YouTube clients are normalized by the manager/service, so
        // the registry must not answer for the raw client package.
        assertNull(
            ShortsPlatformRegistry.maxSessionGapForPackage("app.revanced.android.youtube")
        )
    }

    @Test
    fun officialPackagesMatchFeatures() {
        assertEquals(
            "com.instagram.android",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.INSTAGRAM_REELS)
        )
        assertEquals(
            "com.instagram.android",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.INSTAGRAM_EXPLORE)
        )
        assertEquals(
            "com.snapchat.android",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.SNAPCHAT_SPOTLIGHT)
        )
        assertEquals(
            "com.snapchat.android",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.SNAPCHAT_DISCOVER)
        )
        assertEquals(
            "com.facebook.katana",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.FACEBOOK_REELS)
        )
        assertEquals(
            "com.reddit.frontpage",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.REDDIT_SHORTS)
        )
        assertEquals(
            "com.google.android.youtube",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.YOUTUBE_SHORTS)
        )
    }

    @Test
    fun existingUrlMarkersMatchPositives() {
        assertTrue(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.YOUTUBE_SHORTS,
                "https://m.youtube.com/shorts/abc123"
            )
        )
        assertTrue(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.INSTAGRAM_REELS,
                "https://www.instagram.com/reels/xyz"
            )
        )
        assertTrue(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.SNAPCHAT_SPOTLIGHT,
                "https://web.snapchat.com/spotlight/x"
            )
        )
    }

    @Test
    fun nonMatchingUrlsStayNegative() {
        assertFalse(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.YOUTUBE_SHORTS,
                "https://www.youtube.com/watch?v=abc123"
            )
        )
        assertFalse(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.INSTAGRAM_REELS,
                "https://www.instagram.com/explore/"
            )
        )
        assertFalse(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.FACEBOOK_REELS,
                "https://m.facebook.com/watch/"
            )
        )
    }

    @Test
    fun redditHasNoBrowserUrlMarkers() {
        assertFalse(
            "Reddit must not gain browser matching during migration",
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.REDDIT_SHORTS,
                "https://www.reddit.com/r/shorts"
            )
        )
        assertFalse(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.REDDIT_SHORTS, ""
            )
        )
    }

    @Test
    fun containsSemanticsArePreservedEvenOnCraftedUrls() {
        // Documents the pre-existing substring risk instead of pretending the
        // matching is a proper host check.
        assertTrue(
            ShortsPlatformRegistry.matchesExistingUrl(
                PlatformFeatures.YOUTUBE_SHORTS,
                "https://evil.example/?u=youtube.com/shorts/x"
            )
        )
    }

    @Test
    fun metadataIsCompleteAndReadOnly() {
        val all = ShortsPlatformRegistry.allMetadata
        assertEquals(PlatformFeatures.entries.toSet(), all.keys)
        assertEquals(PlatformFeatures.entries.size, all.size)
        for ((feature, meta) in all) {
            assertEquals(
                "packageFor disagrees with metadata for $feature",
                meta.packageName, ShortsPlatformRegistry.packageFor(feature)
            )
        }
        // The map must reject mutation (put / remove / clear) with
        // UnsupportedOperationException, not merely cast-fail.
        val original = all[PlatformFeatures.REDDIT_SHORTS]
        assertThrows(UnsupportedOperationException::class.java) {
            @Suppress("UNCHECKED_CAST")
            (all as MutableMap<PlatformFeatures, Any>)[PlatformFeatures.REDDIT_SHORTS] =
                "tampered"
        }
        assertThrows(UnsupportedOperationException::class.java) {
            @Suppress("UNCHECKED_CAST")
            (all as MutableMap<PlatformFeatures, Any>).clear()
        }
        // Internal state must not have been written through.
        assertEquals(original, all[PlatformFeatures.REDDIT_SHORTS])
        assertEquals(
            "com.reddit.frontpage",
            ShortsPlatformRegistry.packageFor(PlatformFeatures.REDDIT_SHORTS)
        )
    }

    @Test
    fun urlMarkersAreDeeplyUnmodifiable() {
        for (feature in PlatformFeatures.entries) {
            val meta = ShortsPlatformRegistry.allMetadata[feature]!!
            // add / set(index) / remove / clear must all throw; a plain
            // Kotlin listOf() is only read-only at compile time and MutableList
            // set() on an unmodifiableList must fail too.
            assertThrows(UnsupportedOperationException::class.java) {
                @Suppress("UNCHECKED_CAST")
                (meta.urlMarkers as MutableList<String>).add("evil.example/")
            }
            assertThrows(UnsupportedOperationException::class.java) {
                @Suppress("UNCHECKED_CAST")
                (meta.urlMarkers as MutableList<String>).clear()
            }
            if (meta.urlMarkers.isNotEmpty()) {
                assertThrows(UnsupportedOperationException::class.java) {
                    @Suppress("UNCHECKED_CAST")
                    (meta.urlMarkers as MutableList<String>)[0] = "evil.example/"
                }
                assertThrows(UnsupportedOperationException::class.java) {
                    @Suppress("UNCHECKED_CAST")
                    (meta.urlMarkers as MutableList<String>).removeAt(0)
                }
            }
            // Values must still be the original markers for this feature.
            assertEquals(
                "urlMarkers drifted for $feature",
                ShortsPlatformRegistry.allMetadata[feature]!!.urlMarkers,
                meta.urlMarkers
            )
        }
    }
}
