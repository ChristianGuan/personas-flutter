package co.local.personas.flutter

import org.junit.Assert.*
import org.junit.Test

class CheckpointGateTest {
    @Test fun fastSearchCannotQueueThousandsOfFullSnapshots() {
        val gate=CheckpointGate()
        var snapshots=0
        repeat(10000) { now -> if(gate.tryStart(now.toLong())) {snapshots++;gate.finished()} }
        assertEquals(10,snapshots)
    }
    @Test fun blockedWriterRetainsOnlyOneSnapshotAndAllowsLatestAfterCompletion() {
        val gate=CheckpointGate()
        assertTrue(gate.tryStart(0))
        repeat(60000) {assertFalse(gate.tryStart(it.toLong()))}
        gate.finished()
        assertTrue(gate.tryStart(60000))
        gate.finished()
        assertFalse(gate.tryStart(60999));assertTrue(gate.tryStart(61000))
    }
    @Test fun initialSnapshotAlsoStartsTheCadence() {
        val gate=CheckpointGate(lastStartMs=0)
        assertFalse(gate.tryStart(999));assertTrue(gate.tryStart(1000))
    }
}
