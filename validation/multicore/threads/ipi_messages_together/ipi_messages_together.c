// ipi_messages_together.c
//
// The three kinds of IPI at once, through the one IPI handler of multicore_platform.h: the
// threads library's ticks, TLB shootdowns, and the program's own messages. Core 0 owns the
// Timer and sends ticks. Meanwhile each core sends numbered messages of its own to the next
// core, and starts TLB shootdowns, while a thread of its own counts, so that the ticks have a
// thread to switch to.
//
// Every core:
//   0. it received every message from the core before it, in order, and nothing else reached
//      the program's handler;
//   1. every core answered every shootdown it started;
//   2. it took ticks;
//   3. its counting thread ran, and was joined.

#include "../threads_common.h"

#define TICK       20000
#define MESSAGES   8
#define SHOOTDOWNS 3

static thread_t counters[NUM_CORES];
static volatile uint32_t counts[NUM_CORES];
static volatile uint32_t stop[NUM_CORES];
static volatile uint32_t received[NUM_CORES][MESSAGES + 4];
static volatile uint32_t received_from[NUM_CORES][MESSAGES + 4];
static volatile uint32_t received_count[NUM_CORES];

static void program_handler(void)
{
	uint32_t source, id = this_core_id();
	uint32_t message = (uint32_t) ipi_receive(&source);
	uint32_t n = received_count[id];
	if (n < MESSAGES + 4)
	{
		received[id][n] = message;
		received_from[id][n] = source;
	}
	received_count[id] = n + 1;
}

static void counter(void* argument)
{
	uint32_t id = this_core_id();
	(void) argument;
	while (!stop[id])
		counts[id]++;
}

int main(void)
{
	uint32_t ok = 0, id = this_core_id(), k, polls;
	uint32_t next = (id + 1) % NUM_CORES, previous = (id + NUM_CORES - 1) % NUM_CORES;
	uint32_t unanswered = 0, in_order = 1;
	static volatile uint32_t page[NUM_CORES][1024] __attribute__((aligned(4096)));

	threads_start_on_this_core();
	ipi_start_on_this_core(program_handler);
	tlb_shootdown_start_on_this_core();
	thread_create(&counters[id], thread_stack(0), THREAD_STACK_BYTES, counter, 0);
	sync_cores();
	if (id == 0)
		threads_start_preemption(TICK);

	for (k = 0; k < MESSAGES; k++)
	{
		ipi_send(next, (void*) ((id << 16) | k));
		if (k % 3 == 0 && k / 3 < SHOOTDOWNS)
			unanswered += tlb_shootdown_page((uint32_t) &page[id][0], 0, NUM_CORES);
	}
	// Wait for the messages, and also for ticks and counts. With one core, a core's messages
	// go to itself and arrive at once, before the first tick.
	for (polls = 0; (received_count[id] < MESSAGES || ((volatile threads_core_t*) &threads_cores[id])->ticks < 2
	                 || counts[id] == 0) && polls < 20 * WAIT_LIMIT; polls++)
		;
	stop[id] = 1;
	thread_join(&counters[id]);
	sync_cores();

	if (received_count[id] != MESSAGES)
		in_order = 0;
	for (k = 0; k < MESSAGES && in_order; k++)
		if (received[id][k] != ((previous << 16) | k) || received_from[id][k] != previous)
			in_order = 0;
	if (in_order) ok |= 1 << 0;
	if (unanswered == 0) ok |= 1 << 1;
	if (threads_cores[id].ticks > 0) ok |= 1 << 2;
	if (counts[id] > 0 && thread_done(&counters[id])) ok |= 1 << 3;

	sync_cores();
	if (id == 0)
		threads_stop_preemption();
	report_and_halt(ok, 4);
	return 0;
}
