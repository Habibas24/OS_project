#!/bin/bash

# =====================================================
# Part 2: Scheduling Algorithm
# Priority Scheduling (Non-Preemptive)
# Tie-breaker: SJF (Shortest Burst Time)
# Convention: smaller priority number = higher priority
# =====================================================
#
# Inputs (from Part 1):
#   n, PID[], AT[], BT[], Priority[]
#
# Outputs (for Parts 3 and 4):
#   Execution_Order[]  -> execution order (process indexes)
#   Start_Time[]       -> start time of each process (same index as PID)
#   CT[]               -> completion time of each process (same index as PID)
#   Gantt_Process[]    -> PID or "Idle" for each Gantt block
#   Gantt_Start[]      -> start time of each Gantt block
#   Gantt_End[]        -> end time of each Gantt block
#   g                  -> number of Gantt blocks
# =====================================================

current_time=0      # current CPU time
completed=0         # number of finished processes
g=0                 # number of Gantt blocks (processes + idle periods)

# Helper arrays
declare -a Done                 # 0 = not finished, 1 = finished
declare -a Execution_Order      # order in which processes are executed

# Process timing arrays (same index as PID)
declare -a Start_Time
declare -a CT

# Gantt Chart arrays (indexed by blocks, not by processes)
declare -a Gantt_Process
declare -a Gantt_Start
declare -a Gantt_End

# Initialize all processes as not finished
for ((i=0; i<n; i++))
do
    Done[i]=0
done

# Scheduling loop: repeat until all processes are completed
while (( completed < n ))
do

    selected=-1     # index of the chosen process (-1 means none)

    # Find the best available process
    for ((i=0; i<n; i++))
    do
        # Consider only processes that are not finished and have already arrived
        if (( Done[i] == 0 && AT[i] <= current_time ))
        then

            # First available process found
            if (( selected == -1 ))
            then
                selected=$i

            # Higher priority (smaller number) wins
            elif (( Priority[i] < Priority[selected] ))
            then
                selected=$i

            # Same priority: apply tie-breaking rules
            elif (( Priority[i] == Priority[selected] ))
            then

                # SJF: the shorter burst time wins
                if (( BT[i] < BT[selected] ))
                then
                    selected=$i

                # Same burst time: the earlier arrival wins (FCFS)
                elif (( BT[i] == BT[selected] && AT[i] < AT[selected] ))
                then
                    selected=$i
                fi

            fi
        fi
    done

    # No available process: CPU is Idle
    if (( selected == -1 ))
    then

        # Find the earliest arrival time among unfinished processes
        next_arrival=-1

        for ((i=0; i<n; i++))
        do
            if (( Done[i] == 0 ))
            then
                if (( next_arrival == -1 || AT[i] < next_arrival ))
                then
                    next_arrival=${AT[i]}
                fi
            fi
        done

        # Store the Idle block for the Gantt Chart
        Gantt_Process[g]="Idle"
        Gantt_Start[g]=$current_time
        Gantt_End[g]=$next_arrival
        g=$((g + 1))

        # Jump to the next arrival time
        current_time=$next_arrival

    else

        # Store the index of the selected process in the execution order
        Execution_Order[completed]=$selected

        # Store the process start time (using the process index)
        Start_Time[selected]=$current_time

        # Store the start of the Gantt block
        Gantt_Process[g]=${PID[selected]}
        Gantt_Start[g]=$current_time

        # Execute the process until it finishes (non-preemptive)
        current_time=$((current_time + BT[selected]))

        # Store the completion time (using the process index)
        CT[selected]=$current_time

        # Store the end of the Gantt block
        Gantt_End[g]=$current_time
        g=$((g + 1))

        # Mark the process as completed
        Done[selected]=1
        completed=$((completed + 1))

    fi

done
