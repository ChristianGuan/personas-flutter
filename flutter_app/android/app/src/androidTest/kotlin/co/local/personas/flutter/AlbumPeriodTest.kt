package co.local.personas.flutter

import android.content.ContentValues
import android.graphics.Bitmap
import android.media.ExifInterface
import android.media.MediaScannerConnection
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import co.local.personas.data.MediaStoreAlbums
import kotlinx.coroutines.runBlocking
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import java.util.UUID

/** Emulator-only: creates its own synthetic images and removes only those exact URIs. */
@RunWith(AndroidJUnit4::class)
class AlbumPeriodTest {
    @Test fun filtersBeforeReadingPixelsWithInclusiveStartAndExclusiveEnd() = runBlocking {
        assertTrue(Build.VERSION.SDK_INT >= 29)
        assertTrue(Build.FINGERPRINT.contains("generic") || Build.MODEL.contains("sdk_gphone"))
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val resolver = context.contentResolver
        val folder = "${Environment.DIRECTORY_PICTURES}/HalladinQA-${UUID.randomUUID()}/"
        val start = 1767225600000L
        val end = start + 86400000L
        val created = mutableListOf<android.net.Uri>()
        try {
            for ((index, date) in listOf(start - 1000, start, end - 1000, end).withIndex()) {
                val values = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, "synthetic-$index.jpg")
                    put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
                    put(MediaStore.Images.Media.RELATIVE_PATH, folder)
                    put(MediaStore.Images.Media.DATE_TAKEN, date)
                }
                val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)!!
                created.add(uri)
                val bitmap = Bitmap.createBitmap(8, 8, Bitmap.Config.ARGB_8888)
                try { resolver.openOutputStream(uri)!!.use { assertTrue(bitmap.compress(Bitmap.CompressFormat.JPEG, 100, it)) } }
                finally { bitmap.recycle() }
                resolver.openFileDescriptor(uri, "rw")!!.use { descriptor ->
                    val exif = ExifInterface(descriptor.fileDescriptor)
                    val formatter = SimpleDateFormat("yyyy:MM:dd HH:mm:ss", Locale.US).apply { timeZone = TimeZone.getTimeZone("UTC") }
                    exif.setAttribute(ExifInterface.TAG_DATETIME_ORIGINAL, formatter.format(Date(date)))
                    exif.setAttribute("OffsetTimeOriginal", "+00:00")
                    exif.saveAttributes()
                }
                val path = resolver.query(uri, arrayOf(MediaStore.Images.Media.DATA), null, null, null)!!.use {
                    assertTrue(it.moveToFirst()); it.getString(0)
                }
                val scanned = CountDownLatch(1)
                MediaScannerConnection.scanFile(context, arrayOf(path), arrayOf("image/jpeg")) { _, _ -> scanned.countDown() }
                assertTrue("Synthetic metadata scan timed out", scanned.await(15, TimeUnit.SECONDS))
                resolver.query(uri, arrayOf(MediaStore.Images.Media.DATE_TAKEN), null, null, null)!!.use {
                    assertTrue(it.moveToFirst()); assertEquals(date, it.getLong(0))
                }
            }
            val source = MediaStoreAlbums(context)
            val album = source.albums().single { it.name == folder.trimEnd('/').substringAfterLast('/') }
            assertEquals(4, album.count)
            assertEquals(created.map { it.lastPathSegment }.toSet(), source.photos(album.key).map { it.lastPathSegment }.toSet())
            assertEquals(setOf(created[1].lastPathSegment, created[2].lastPathSegment), source.photos(album.key, start, end).map { it.lastPathSegment }.toSet())
            assertTrue(source.photos(album.key, end + 1, end + 2).isEmpty())
            assertEquals(created.map { it.lastPathSegment }.toSet(), source.photos(album.key).map { it.lastPathSegment }.toSet())
        } finally { created.forEach { resolver.delete(it, null, null) } }
    }
    @Test fun missingCaptureDateUsesMediaStoreAddedDate() = runBlocking {
        assertTrue(Build.VERSION.SDK_INT >= 29)
        assertTrue(Build.FINGERPRINT.contains("generic") || Build.MODEL.contains("sdk_gphone"))
        val context=InstrumentationRegistry.getInstrumentation().targetContext
        val resolver=context.contentResolver
        val folder="${Environment.DIRECTORY_PICTURES}/HalladinMissingDate-${UUID.randomUUID()}/"
        val uri=resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME,"no-exif.jpg")
            put(MediaStore.Images.Media.MIME_TYPE,"image/jpeg")
            put(MediaStore.Images.Media.RELATIVE_PATH,folder)
        })!!
        try {
            val bitmap=Bitmap.createBitmap(8,8,Bitmap.Config.ARGB_8888)
            try {resolver.openOutputStream(uri)!!.use {assertTrue(bitmap.compress(Bitmap.CompressFormat.JPEG,90,it))}} finally {bitmap.recycle()}
            val path=resolver.query(uri,arrayOf(MediaStore.Images.Media.DATA),null,null,null)!!.use {assertTrue(it.moveToFirst());it.getString(0)}
            val scanned=CountDownLatch(1)
            MediaScannerConnection.scanFile(context,arrayOf(path),arrayOf("image/jpeg")){_,_->scanned.countDown()}
            assertTrue(scanned.await(15,TimeUnit.SECONDS))
            resolver.update(uri,ContentValues().apply {put(MediaStore.Images.Media.DATE_TAKEN,0L)},null,null)
            val added=resolver.query(uri,arrayOf(MediaStore.Images.Media.DATE_TAKEN,MediaStore.Images.Media.DATE_ADDED),null,null,null)!!.use {
                assertTrue(it.moveToFirst());assertEquals(0L,it.getLong(0));it.getLong(1)*1000
            }
            val source=MediaStoreAlbums(context)
            val album=source.albums().single {it.name==folder.trimEnd('/').substringAfterLast('/')}
            assertEquals(listOf(uri.lastPathSegment),source.photos(album.key,added,added+1000).map {it.lastPathSegment})
            assertTrue(source.photos(album.key,added-1000,added).isEmpty())
        } finally {resolver.delete(uri,null,null)}
    }

}
