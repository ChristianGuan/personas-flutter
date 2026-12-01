package co.local.personas.flutter

import android.graphics.*
import android.net.Uri
import android.os.*
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import co.local.personas.data.*
import kotlinx.coroutines.*
import org.json.*
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicLong

/** Independent native harness. Real source/decode/YuNet/SFace/comparison/cache; no personal files. */
@RunWith(AndroidJUnit4::class)
class PipelineReadinessTest {
 @Test fun completePipeline() = runBlocking {
  val inst=InstrumentationRegistry.getInstrumentation();val context=inst.targetContext;val args=InstrumentationRegistry.getArguments()
  check(args.getString("localBenchmark")=="true")
  val count=args.getString("count","100").toInt();check(count in 1..20000)
  val profile=args.getString("profile","legacy");val phase=args.getString("phase","all")
  val assets=inst.context.assets
  val corpus=File(context.cacheDir,"readiness-corpus-v1").also {it.mkdirs()}
  val extra=maxOf(10,count/10)
  // Every file has unique pixels and encoding; transforms are load fixtures, not independent identities.
  for(i in 0 until count+extra) {
   val output=File(corpus,"$i.jpg");if(output.isFile)continue
   val subject=i%40+1;val pose=(i/40)%10+1
   val original=assets.open("qa-filter/s%02d-%02d.png".format(subject,pose)).use { BitmapFactory.decodeStream(it) }
   val (w,h)=when(i%20){0->720 to 960;in 1..3->320 to 240;else->128 to 160}
   val bitmap=Bitmap.createBitmap(w,h,Bitmap.Config.ARGB_8888);val canvas=Canvas(bitmap)
   val paint=Paint(Paint.FILTER_BITMAP_FLAG)
   canvas.drawColor(Color.rgb((i*37)%256,(i*67)%256,(i*97)%256))
   canvas.drawBitmap(original,null,Rect(0,0,w,h-16),paint)
   paint.color=Color.WHITE;paint.textSize=12f;canvas.drawText("fixture $i",2f,(h-2).toFloat(),paint)
   output.outputStream().use {check(bitmap.compress(Bitmap.CompressFormat.JPEG,90,it))}
   bitmap.recycle();original.recycle()
  }
  val source=ContentPhotos(context.contentResolver)
  val perf=FacePerformance()
  val maxHeap=Runtime.getRuntime().maxMemory()
  val budget=if(profile=="legacy")20L*1024*1024 else AnalysisCache.recommendedBytes(maxHeap,false)
  val entries=if(profile=="legacy")1024 else (budget/768).toInt()
  val aliases=if(profile=="legacy")2048 else entries
  fun engine()=OpenCvFaces(context,true,perf,AnalysisCache(budget,entries),aliases)
  var engine=engine()
  val worker=Executors.newSingleThreadExecutor().asCoroutineDispatcher()
  suspend fun reference(subject:Int):List<FloatArray> = withContext(worker) {
   val bitmap=assets.open("qa-filter/s%02d-01.png".format(subject)).use {BitmapFactory.decodeStream(it)}
   try {engine.analyzeReference(bitmap).map {it.embedding}.also {check(it.isNotEmpty())}} finally {bitmap.recycle()}
  }
  val refA=reference(1);val refB=reference(2)
  val rows=JSONArray()
  suspend fun scenario(name:String, ids:List<Uri>, refs:List<FloatArray>) {
   perf.reset();val cacheBefore=engine.cacheDiagnostics();val timers=mutableMapOf<String,Long>()
   var processed=0;var matches=0;var errors=0;var first:Double?=null
   val peakPss=AtomicLong();val peakJava=AtomicLong();val peakNative=AtomicLong();val peakDelay=AtomicLong()
   val sampler=Executors.newSingleThreadScheduledExecutor();val handler=Handler(Looper.getMainLooper())
   fun sample(){val memory=Debug.MemoryInfo();Debug.getMemoryInfo(memory);peakPss.accumulateAndGet(memory.totalPss.toLong(),::maxOf);val rt=Runtime.getRuntime();peakJava.accumulateAndGet(rt.totalMemory()-rt.freeMemory(),::maxOf);peakNative.accumulateAndGet(Debug.getNativeHeapAllocatedSize(),::maxOf);val posted=SystemClock.elapsedRealtimeNanos();handler.post {peakDelay.accumulateAndGet(SystemClock.elapsedRealtimeNanos()-posted,::maxOf)}}
   sample();sampler.scheduleAtFixedRate({sample()},250,250,TimeUnit.MILLISECONDS)
   val digest=MessageDigest.getInstance("SHA-256");val started=SystemClock.elapsedRealtimeNanos();val cpu=android.os.Process.getElapsedCpuTime()
   try {
    BatchPhotoSearch(source,engine,worker,BatchPhotoSearch.recommendedPrefetchBitmapBytes(maxHeap,false)).run(ids,refs,onMetrics={m->m.forEach {(k,v)->timers[k]=(timers[k]?:0)+v}}){_,result->
     processed++;val found=result.getOrNull();if(found==null)errors++ else if(found.matched){matches++;if(first==null)first=(SystemClock.elapsedRealtimeNanos()-started)/1e6}
     digest.update((found?.decision?.name?:"ERROR").toByteArray())
    }
   } finally {sampler.shutdownNow();sampler.awaitTermination(2,TimeUnit.SECONDS)}
   val elapsed=(SystemClock.elapsedRealtimeNanos()-started)/1e6;sample();val after=engine.cacheDiagnostics()
   assertEquals(ids.size,processed);assertEquals(0,errors)
   val row=JSONObject().put("scenario",name).put("photos",ids.size).put("elapsedMs",elapsed).put("photosPerSecond",ids.size*1000/elapsed)
    .put("firstMatchMs",first?:JSONObject.NULL).put("cpuMs",android.os.Process.getElapsedCpuTime()-cpu).put("peakPssKb",peakPss.get()).put("peakJavaBytes",peakJava.get()).put("peakNativeBytes",peakNative.get()).put("mainLooperMaxDelayMs",peakDelay.get()/1e6)
    .put("detectionMs",(perf.fullDetectionNs+perf.scaledDetectionNs)/1e6).put("embeddingMs",perf.embeddingNs/1e6).put("comparisonMs",perf.comparisonNs/1e6).put("conversionMs",perf.conversionNs/1e6)
    .put("detections",perf.detections).put("embeddingInferences",perf.embeddings).put("errors",errors).put("matches",matches).put("timers",JSONObject(timers))
    .put("cache",JSONObject(after)).put("evictionsInScenario",after.getValue("evictions")-cacheBefore.getValue("evictions")).put("decisionDigest",digest.digest().joinToString(""){"%02x".format(it)})
   rows.put(row)
   File(context.filesDir,"readiness-$profile-$count-$phase.json").writeText(JSONObject().put("samples",rows).toString())
   inst.sendStatus(0,Bundle().apply {putString("progress",row.toString())})
  }
  fun uris(n:Int)=(0 until n).map {Uri.fromFile(File(corpus,"$it.jpg"))}
  try {
   if(phase=="restart")scenario("F_actual_process_restart",uris(count),refA)
   else {
    scenario("A_first_search",uris(count),refA)
    scenario("B_same_person",uris(count),refA)
    scenario("C_other_person",uris(count),refB)
    scenario("D_new_photos",uris(count+extra),refA)
    // Filter selection is deterministic fixture metadata; native date-query correctness tested separately.
    scenario("E_date_subset",uris(count).filterIndexed {i,_->i%12==0},refA)
   }
  } finally {worker.close()}
  val report=JSONObject().put("profile",profile).put("count",count).put("phase",phase).put("maxHeapBytes",maxHeap).put("budgetBytes",budget).put("maxEntries",entries)
   .put("fixture","unique transformed AT&T photos; synthetic load, not 20k independent photos").put("uiScope","native main-looper delay; not Flutter frame timings").put("samples",rows)
  inst.sendStatus(0,Bundle().apply {putString("metrics",report.toString())})
 }
}
