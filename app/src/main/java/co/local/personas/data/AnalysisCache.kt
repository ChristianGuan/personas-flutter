package co.local.personas.data

/** Complete detections, with explicitly uncomputed embeddings after an early match. */
class DetectedPhoto(val rows: List<FloatArray>) {
    val embeddings: Array<FloatArray?> = arrayOfNulls(rows.size)
    // Reserve the eventual embeddings too, so completing an entry cannot exceed the budget.
    val reservedBytes: Long = 768L + rows.size * 768L
}

/** Worker-confined, bounded session memory. No URI, bitmap or disk persistence. */
class AnalysisCache(private val maxBytes: Long=20L*1024*1024,val maxEntries: Int=1024) {
    companion object {
        /** At most a sixth of the managed heap; smaller budget on low-RAM/low-memory devices.
         * Reservations include key/alias/container overhead and all eventual face vectors. */
        fun recommendedBytes(maxHeapBytes: Long, lowMemory: Boolean): Long =
            minOf(if(lowMemory)8L*1024*1024 else 32L*1024*1024,
                (maxHeapBytes / if(lowMemory)16 else 6).coerceAtLeast(0))
        fun adaptive(maxHeapBytes: Long, lowMemory: Boolean): AnalysisCache {
            val bytes=recommendedBytes(maxHeapBytes,lowMemory)
            return AnalysisCache(bytes,(bytes/768).toInt())
        }
    }
    var onRemoval: (String)->Unit = {}
    private val entries=LinkedHashMap<String,DetectedPhoto>(16,0.75f,true)
    var reservedBytes: Long=0; private set
    val size: Int get()=entries.size
    var hits = 0L; private set
    var misses = 0L; private set
    var evictions = 0L; private set
    var peakReservedBytes = 0L; private set
    fun diagnostics() = mapOf("hits" to hits, "misses" to misses, "evictions" to evictions,
        "entries" to size.toLong(), "reservedBytes" to reservedBytes, "peakReservedBytes" to peakReservedBytes)
    init {require(maxBytes>=0 && maxEntries>=0)}
    operator fun get(key: String): DetectedPhoto? = entries[key].also { if(it == null) misses++ else hits++ }
    fun put(key: String,photo: DetectedPhoto) {
        entries.remove(key)?.let {reservedBytes-=it.reservedBytes;onRemoval(key)}
        if(photo.reservedBytes>maxBytes || maxEntries==0) {onRemoval(key);return}
        entries[key]=photo;reservedBytes+=photo.reservedBytes
        val iterator=entries.entries.iterator()
        while(reservedBytes>maxBytes || entries.size>maxEntries) {
            val removed=iterator.next();reservedBytes-=removed.value.reservedBytes;val oldKey=removed.key;iterator.remove();evictions++;onRemoval(oldKey)
        }
        peakReservedBytes=maxOf(peakReservedBytes,reservedBytes)
    }
    fun clear() {entries.keys.forEach(onRemoval);entries.clear();reservedBytes=0}
}
