package co.local.personas.flutter

import android.graphics.BitmapFactory
import android.graphics.Bitmap
import co.local.personas.domain.Matching
import android.net.Uri
import android.os.Bundle
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import co.local.personas.data.*
import kotlinx.coroutines.*
import org.json.JSONObject
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import java.io.File
import java.util.concurrent.Executors

@RunWith(AndroidJUnit4::class)
class PipelineCriticalTest {
 @Test fun corruptMissingDeniedAndCancelledInputsDoNotPoisonThePipeline() = runBlocking {
  val inst=InstrumentationRegistry.getInstrumentation();val context=inst.targetContext
  check(InstrumentationRegistry.getArguments().getString("localBenchmark")=="true")
  val dir=File(context.cacheDir,"critical-fixtures").also {it.mkdirs()}
  val good=File(dir,"good.png").also {f->inst.context.assets.open("face.png").use {input->f.outputStream().use {input.copyTo(it)}}}
  val corrupt=File(dir,"broken.jpg").also {it.writeBytes(byteArrayOf(1,2,3,4))}
  val missing=File(dir,"deleted.png");good.copyTo(missing,overwrite=true)
  val denied=Uri.parse("content://halladin.qa/permission-revoked")
  val real=ContentPhotos(context.contentResolver)
  val source=object:PhotoSource {
   override suspend fun decode(uri:Uri)=real.decode(uri)
   override suspend fun prepare(uri:Uri,mayReuse:(String)->Boolean):PreparedPhoto {
    if(uri==denied)throw SecurityException("QA permission revoked")
    return real.prepare(uri,mayReuse)
   }
   override suspend fun decodePrepared(uri:Uri,photo:PreparedPhoto)=real.decodePrepared(uri,photo)
  }
  val worker=Executors.newSingleThreadExecutor().asCoroutineDispatcher();val engine=OpenCvFaces(context,cache=AnalysisCache(maxEntries=1))
  try {
   val bitmap=BitmapFactory.decodeFile(good.absolutePath)
   val refs=withContext(worker){engine.analyzeReference(bitmap).map {it.embedding}};bitmap.recycle();assertTrue(refs.isNotEmpty())
   var completed=0;var errors=0;var matches=0
   val inputs=listOf(Uri.fromFile(good),Uri.fromFile(corrupt),Uri.fromFile(missing),denied,Uri.fromFile(good))
   BatchPhotoSearch(source,engine,worker).run(inputs,refs){_,r->completed++;if(completed==1)missing.delete();if(r.isFailure)errors++ else if(r.getOrThrow().matched)matches++}
   assertEquals(5,completed);assertEquals(3,errors);assertEquals(2,matches)
   var processed=0
   val cancelled=launch {BatchPhotoSearch(source,engine,worker).run(List(5000){Uri.fromFile(good)},refs){_,_->processed++;if(processed==3)cancel()}}
   cancelled.join();assertTrue(cancelled.isCancelled);assertEquals(3,processed)
   val saved=processed;delay(100);assertEquals(saved,processed)
   var afterCancel=0
   BatchPhotoSearch(source,engine,worker).run(listOf(Uri.fromFile(good)),refs){_,r->assertTrue(r.getOrThrow().matched);afterCancel++}
   assertEquals(1,afterCancel)
   val prepared=real.prepare(Uri.fromFile(good)){false}
   val encoded=prepared.encodedKey!!
   withContext(worker){engine.matchPrepared(prepared.bitmap!!,Matching.prepare(refs),encoded)}
   assertTrue(engine.mayReuseEncoded(encoded))
   withContext(worker){engine.matchPrepared(prepared.bitmap!!,Matching.prepare(refs),"qa-second-encoding")}
   prepared.release();assertFalse(engine.mayReuseEncoded(encoded));assertTrue(engine.mayReuseEncoded("qa-second-encoding"))
   val blank=Bitmap.createBitmap(32,32,Bitmap.Config.ARGB_8888)
   try {withContext(worker){engine.matchPrepared(blank,Matching.prepare(refs),"qa-blank-encoded")}} finally {blank.recycle()}
   assertFalse("Evicted detections must drop their encoded hint",engine.mayReuseEncoded("qa-second-encoding"))
   withContext(worker){engine.clearAnalysisCache()};assertEquals(0L,engine.cacheDiagnostics().getValue("entries"))
   val report=JSONObject().put("nativeCorruptAndMissingFiles",true).put("fileDeletedDuringProcessing",true).put("permissionExceptionContinues",true).put("permissionScope","injected SecurityException; OS revocation validated separately")
    .put("processed",completed).put("visibleErrors",errors).put("validMatches",matches).put("cancelledAt",processed).put("lateEvents",0).put("subsequentSearchWorks",true).put("clearCacheEntries",0).put("evictedAliasRemoved",true).put("encodedVariantEvictsPreviousInTinyCache",true)
   inst.sendStatus(0,Bundle().apply{putString("metrics",report.toString())})
  }finally {worker.close();dir.deleteRecursively()}
 }
}
