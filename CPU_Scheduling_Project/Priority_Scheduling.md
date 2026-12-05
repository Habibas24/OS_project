# CPU Scheduling Simulation Project
## Part 2: Scheduling Algorithm Module

### 1. Introduction
The Scheduling Algorithm module is the second stage of the CPU Scheduling Simulation project. It takes the process data collected by the Input module, decides the execution order of the processes, and records the timing information needed by the calculation and Gantt chart modules.

### 2. Objectives
- Implement Priority Scheduling (Non-preemptive).
- Select the process with the highest priority.
- Consider Arrival Time (only arrived processes can be selected).
- Use SJF to break ties between processes with the same priority.
- Handle CPU Idle time when no process is ready.
- Determine the execution order of all processes.
- Store the timing data for Parts 3 and 4.

### 3. Algorithm Description

**Convention:** a smaller priority number means a higher priority.

Whenever the CPU becomes free, the algorithm looks at all processes that have arrived (`AT <= current_time`) and are not finished yet, then selects:

1. The process with the highest priority (smallest priority number).
2. If priorities are equal, the process with the shortest Burst Time (SJF).
3. If Burst Times are also equal, the process that arrived first (FCFS).
4. If Arrival Times are also equal, the process that appears first in the input is selected.

The algorithm is **non-preemptive**: once a process starts, it runs until it finishes.

If no process is ready, the CPU is **Idle**. The current time jumps to the next arrival time, and an Idle block is recorded.

### 4. Implementation

The module was implemented using Bash scripting.

The main commands and programming concepts used are:

- `while` loop: Repeats until all processes are completed.
- `for` loops: Search for the best ready process and the next arrival time.
- `if` / `elif` conditions: Apply priority, SJF, and FCFS selection rules.
- Bash arrays: Store the results.
- Arithmetic expressions `(( ))`: Compare values and update the current time.

### 5. Data Storage

**Inputs (from Part 1):** `n`, `PID[]`, `AT[]`, `BT[]`, `Priority[]`

**Outputs (for Parts 3 and 4):**

| Array | Description | Used by |
|---|---|---|
| `Execution_Order[]` | Execution order (process indexes) | Part 3 and Part 4 |
| `Start_Time[]` | Start time of each process | Part 3 |
| `CT[]` | Completion Time of each process | Part 3 |
| `Gantt_Process[]` | PID or `Idle` for each Gantt block | Part 4 |
| `Gantt_Start[]` | Start time of each Gantt block | Part 4 |
| `Gantt_End[]` | End time of each Gantt block | Part 4 |
| `g` | Number of Gantt blocks | Part 4 |

Helper array: `Done[]` marks whether each process has finished (0 = not finished, 1 = finished).

**Notes:**
- `Start_Time[]` and `CT[]` use the same index as `PID[]`, so `CT[i]` belongs to `PID[i]`.
- The Gantt arrays are indexed by blocks, not by processes. The number of blocks equals the number of processes plus the number of Idle periods, which is why `g` is a separate counter from `completed`.

### 6. Testing and Results

**Test 1: Idle time and priority tie**

| PID | AT | BT | Priority |
|---|---|---|---|
| P1 | 0 | 5 | 2 |
| P2 | 1 | 3 | 1 |
| P3 | 2 | 2 | 1 |
| P4 | 20 | 4 | 3 |

Execution order: `P1 -> P3 -> P2 -> P4`

| Block | Start | End |
|---|---|---|
| P1 | 0 | 5 |
| P3 | 5 | 7 |
| P2 | 7 | 10 |
| Idle | 10 | 20 |
| P4 | 20 | 24 |

P2 and P3 have the same priority, so P3 runs first because its Burst Time is shorter (SJF). The CPU is idle from time 10 to 20 because P4 has not arrived yet.

**Test 2: All processes arrive at time 0**

| PID | AT | BT | Priority |
|---|---|---|---|
| P1 | 0 | 4 | 2 |
| P2 | 0 | 2 | 1 |
| P3 | 0 | 3 | 1 |

Execution order: `P2 -> P3 -> P1`

P2 and P3 have the highest priority, and P2 runs first because it has the shorter Burst Time. P1 runs last because it has the lowest priority.

### 7. Conclusion

The Scheduling Algorithm module was implemented using Bash and tested with different scenarios. It correctly applies Priority Scheduling with SJF tie-breaking, respects Arrival Times, and handles CPU Idle periods.

The module stores its results in organized arrays and is prepared for integration with the calculation and Gantt chart modules.
