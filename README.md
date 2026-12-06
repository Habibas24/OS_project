# 🖥️ CPU Scheduling Simulation

A Bash-based simulator for **Priority Scheduling (Non-Preemptive)** that uses **SJF (Shortest Job First)** to break ties between processes with equal priority. It draws a **Gantt Chart** in the terminal, handles **CPU idle time**, and calculates **CT, TAT, WT** and their averages.

---

## 📌 Table of Contents

- [Features](#-features)
- [How the Algorithm Works](#-how-the-algorithm-works)
- [Getting Started](#-getting-started)
- [Usage](#-usage)
- [Input Validation](#-input-validation)
- [Test Scenarios](#-test-scenarios)
- [Sample Output](#-sample-output)
- [Formulas](#-formulas)
- [Project Structure](#-project-structure)
- [Team](#-team)

---

## ✨ Features

- **Priority Scheduling** (non-preemptive) – smaller number = higher priority
- **SJF tie-break** – equal priority → shortest burst time wins (then earliest arrival)
- Respects **Arrival Time** and handles processes that have not arrived yet
- **CPU Idle Time** detection, shown directly in the Gantt Chart
- **Terminal Gantt Chart** with aligned time markers
- Formatted results table with **CT, TAT, WT** and **average WT / TAT**
- **CPU utilization** and total idle time
- Strong **input validation** (letters, negatives, zero, duplicate PIDs, ...)
- **5 built-in test scenarios** with hand-calculated expected values and automatic PASS/FAIL checking

---

## 🧠 How the Algorithm Works

At every scheduling decision, the simulator looks at the processes that **have already arrived** and are **not finished**, then picks one using these rules:

| Step | Rule |
|------|------|
| 1 | Smallest **priority number** wins (highest priority) |
| 2 | If priorities are equal → smallest **burst time** wins (SJF) |
| 3 | If burst times are also equal → earliest **arrival time** wins (FCFS) |
| 4 | If **no process** has arrived yet → the CPU stays **Idle** until the next arrival |

The selected process runs to completion (**non-preemptive**), then the decision is repeated.

---

## 🚀 Getting Started

**Requirements:** Bash and `awk` (available by default on Linux, macOS, and WSL / Git Bash on Windows).

```bash
git clone <your-repo-url>
cd <your-repo-folder>
chmod +x main.sh
./main.sh
```

---

## ▶️ Usage

| Command | Description |
|---------|-------------|
| `./main.sh` | Interactive menu |
| `./main.sh --manual` | Enter your own processes |
| `./main.sh --test` | Run **all** built-in test scenarios |
| `./main.sh --test N` | Run test scenario `N` (1–5) |
| `./main.sh --help` | Show help |

### Interactive menu

```
====================================
       CPU SCHEDULING SIMULATION
  Priority Scheduling + SJF (tie-break)
====================================
  1) Enter processes manually
  2) Run all test scenarios
  3) Run one test scenario
  4) Exit
```

For each process you enter: **PID**, **Arrival Time**, **Burst Time**, and **Priority**.

---

## 🛡️ Input Validation

| Field | Rule |
|-------|------|
| Number of processes | Positive integer |
| PID | Not empty, no spaces, unique, and not the reserved word `Idle` |
| Arrival Time | Non-negative integer |
| Burst Time | Positive integer (> 0) |
| Priority | Positive integer (> 0) |

Invalid input is rejected and the question is asked again.

---

## 🧪 Test Scenarios

All expected values were calculated by hand, and the script compares them with the actual output automatically.

| # | Scenario | Processes (PID, AT, BT, Priority) | Expected Order | Avg WT | Avg TAT | Idle |
|---|----------|-----------------------------------|----------------|--------|---------|------|
| 1 | All arrive at time 0 | P1(0,5,2) P2(0,3,1) P3(0,4,3) | P2 → P1 → P3 | 3.67 | 7.67 | 0 |
| 2 | Different arrival times | P1(0,6,2) P2(2,4,1) P3(3,2,3) | P1 → P2 → P3 | 3.67 | 7.67 | 0 |
| 3 | Different arrivals with CPU Idle | P1(2,3,1) P2(8,2,2) | P1 → P2 | 0.00 | 2.50 | 5 |
| 4 | Equal priorities (proves SJF) | P1(0,8,1) P2(0,3,1) P3(0,5,1) | P2 → P3 → P1 | 3.67 | 9.00 | 0 |
| 5 | Mixed: priority + SJF + Idle | P1(0,3,2) P2(1,2,1) P3(2,1,1) P4(10,2,3) | P1 → P3 → P2 → P4 | 1.00 | 3.00 | 4 |

Run them all:

```bash
./main.sh --test
```

The command exits with code `0` if all tests pass, and `1` otherwise.

> **Why does Test 2 start with P1 even though P2 has a higher priority?**
> At time 0 only P1 has arrived, and the algorithm is non-preemptive, so P1 runs to completion first.

---

## 📺 Sample Output

Test 5 (mixed scenario):

```
Execution Order: P1 -> P3 -> P2 -> P4

==============================================
              CPU GANTT CHART
==============================================
+---------------+-----+----------+--------------------+----------+
|      P1       | P3  |    P2    |        Idle        |    P4    |
+---------------+-----+----------+--------------------+----------+
0               3     4          6                    10         12

========== Gantt Block Details ==========
Process      Start Time      End Time        Duration
P1           0               3               3
P3           3               4               1
P2           4               6               2
Idle         6               10              4
P4           10              12              2
==========================================
Total CPU Idle Time : 4
Total Time          : 12
CPU Utilization     : 66.67%

========== Time Calculations ==========
PID        AT         BT         CT         TAT        WT
P1         0          3          3          3          0
P3         2          1          4          2          1
P2         1          2          6          5          3
P4         10         2          12         2          0
==========================================
Average Waiting Time    : 1.00
Average Turnaround Time : 3.00
```

---

## 📐 Formulas

```
CT  (Completion Time)  = time at which the process finishes
TAT (Turnaround Time)  = CT  - AT
WT  (Waiting Time)     = TAT - BT
Average WT  = sum(WT)  / number of processes
Average TAT = sum(TAT) / number of processes
CPU Utilization = (Total Time - Idle Time) / Total Time × 100
```

---

## 🗂️ Project Structure

`main.sh` is organized in 5 parts, one per team member. All parts share the same global arrays:

| Part | Responsibility | Main functions |
|------|----------------|----------------|
| 1 | Input & Validation | `read_input`, `read_number`, `show_process_info` |
| 2 | Scheduling Algorithm | `schedule` |
| 3 | Time Calculations | `calculate`, `print_time_table` |
| 4 | Gantt Chart & Output | `display_gantt`, `print_execution_order` |
| 5 | Testing & Integration | `run_test`, `run_scenario`, `run_all_tests`, `main_menu` |

### Shared data structures

| Array | Meaning | Filled by |
|-------|---------|-----------|
| `PID[]`, `AT[]`, `BT[]`, `Priority[]` | Process input data | Part 1 |
| `Execution_Order[]` | Process indexes in execution order | Part 2 |
| `Start_Time[]`, `CT[]` | Start / completion time per process | Part 2 |
| `Gantt_Process[]`, `Gantt_Start[]`, `Gantt_End[]`, `g` | Gantt blocks (including `Idle`) | Part 2 |
| `TAT[]`, `WT[]`, `avg_tat`, `avg_wt` | Calculated times | Part 3 |

Execution flow:

```
read_input → schedule → calculate → print_execution_order → display_gantt → print_time_table
```

---

## 👩‍💻 Team

| Member | Part | Name |
|--------|------|------|
| 1 | Input & Validation | _Habiba Adel_ |
| 2 | Scheduling Algorithm | _Habiba Hossam_ |
| 3 | Time Calculations | _Habiba Ahmed_ |
| 4 | Gantt Chart & Output | _Basmala Hussein_ |
| 5 | Testing & Integration | _Roaa Hamada_ |

---

## 📄 License

This project was created for educational purposes as part of a university course.
