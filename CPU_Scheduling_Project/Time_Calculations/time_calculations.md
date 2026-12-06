# CPU Scheduling Simulation – Part 3: Time Calculations

## 1. Project Overview

This project implements a CPU Scheduling Simulation using Bash Script.

The scheduling algorithm used in this project is Priority Scheduling (Non-Preemptive), with SJF (Shortest Job First) used to break ties between processes with the same priority.

The project is divided into five parts, and this part is responsible for calculating the execution times of the processes and their averages.

## 2. My Part: Time Calculations

The code is responsible to calculate the following values for each process:

- Completion Time (CT)
- Turnaround Time (TAT)
- Waiting Time (WT)
- Average Waiting Time
- Average Turnaround Time

The Completion Time is already calculated by Part 2 (Scheduling Algorithm), so my code uses the existing CT values to calculate TAT and WT.

## 3. Input Data

The code uses the following variables and arrays from the previous parts:

| Variable | Description |
|---|---|
| `n` | Number of processes |
| `PID[]` | Process IDs |
| `AT[]` | Arrival Times |
| `BT[]` | Burst Times |
| `CT[]` | Completion Times |
| `Execution_Order[]` | The order in which processes are executed |

The code also creates two new arrays:

- `TAT[]`: Stores the Turnaround Time of each process.
- `WT[]`: Stores the Waiting Time of each process.

## 4. Time Calculation Formulas

### Completion Time (CT)

Completion Time is the time at which a process finishes execution.

It is calculated by the scheduling algorithm in Part 2.

### Turnaround Time (TAT)

Turnaround Time is the total time a process spends in the system, from its arrival until its completion.

Formula:

`TAT = CT - AT`

### Waiting Time (WT)

Waiting Time is the total time a process spends waiting for the CPU.

Formula:

`WT = TAT - BT`

### Average Waiting Time

The average waiting time is calculated by adding the waiting times of all processes and dividing the result by the number of processes.

Formula:

`Average WT = Sum of all WT / n`

### Average Turnaround Time

The average turnaround time is calculated by adding the turnaround times of all processes and dividing the result by the number of processes.

Formula:

`Average TAT = Sum of all TAT / n`

## 5. Code Explanation

### Step 1: Declare Arrays

The code declares two arrays:

`TAT[]` and `WT[]`

These arrays store the calculated turnaround time and waiting time for each process.

### Step 2: Initialize Total Variables

Two variables are initialized:

- `sum_wt = 0`
- `sum_tat = 0`

They are used to store the total waiting time and total turnaround time of all processes.

### Step 3: Calculate TAT and WT

A `for` loop goes through all processes.

For each process, the code calculates:

`TAT[i] = CT[i] - AT[i]`

Then:

`WT[i] = TAT[i] - BT[i]`

The calculated values are stored in the corresponding arrays.

The code also adds each process's waiting time and turnaround time to the total variables.

### Step 4: Calculate the Averages

The code uses `awk` to calculate the average waiting time and average turnaround time.

`awk` is used because Bash integer arithmetic does not directly support decimal results.

The expression:

`printf "%.2f"`

formats the result to display two decimal places.

For example, a result of `3.333333` is displayed as `3.33`.

### Step 5: Display the Results

The code uses `printf` to display a formatted table containing:

- PID
- Arrival Time
- Burst Time
- Completion Time
- Turnaround Time
- Waiting Time

The results are displayed according to the execution order stored in `Execution_Order[]`.

This ensures that the processes appear in the order in which they actually execute, rather than their original input order.

Finally, the code displays the average waiting time and average turnaround time.

## 6. Example

Consider the following process:

| PID | AT | BT | CT |
|---|---:|---:|---:|
| P1 | 2 | 4 | 9 |

Turnaround Time:

`TAT = CT - AT`

`TAT = 9 - 2 = 7`

Waiting Time:

`WT = TAT - BT`

`WT = 7 - 4 = 3`

Therefore, the process has a turnaround time of 7 time units and a waiting time of 3 time units.

## 7. Integration with Other Parts

This part is integrated with Part 2 (Scheduling Algorithm).

Part 2 provides the process execution order and completion times.

Part 3 uses these values to calculate TAT, WT, and their averages.

The code is placed after the scheduling loop in the final Bash script.

All parts must be combined into the same Bash script, or executed in a way that preserves the arrays and variables shared between them.

## 8. Conclusion

This part completes the time calculations required by the CPU Scheduling Simulation.

It calculates the turnaround time and waiting time for every process, calculates their averages, and displays the results in a formatted table.

These results help evaluate the performance of the scheduling algorithm and can be used to compare different scheduling methods.
