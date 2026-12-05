#!/bin/bash
# Priority Scheduling with SJF
# Non-Preemptive

# Initialize the current CPU time
current_time=0

# Count the number of completed processes
completed=0

# Count the total number of Gantt Chart blocks, including Idle blocks
g=0
declare -a Done
declare -a Execution_Order

# Process timing arrays (same index as PID)
declare -a Start_Time
declare -a CT

# Gantt Chart arrays (separate block indexes)
declare -a Gantt_Process
declare -a Gantt_Start
declare -a Gantt_End

# Initialize all processes
for ((i=0; i<n; i++))
do
    Done[i]=0
done

# Scheduling loop
while (( completed < n ))
do

    selected=-1

    # Find the best available process
    for ((i=0; i<n; i++))
    do
        if (( Done[i] == 0 && AT[i] <= current_time ))
        then

            if (( selected == -1 ))
            then
                selected=$i

            elif (( Priority[i] < Priority[selected] ))
            then
                selected=$i

            elif (( Priority[i] == Priority[selected] ))
            then

                if (( BT[i] < BT[selected] ))
                then
                    selected=$i

                elif (( BT[i] == BT[selected] && AT[i] < AT[selected] ))
                then
                    selected=$i
                fi

            fi
        fi
    done

    # No available process: CPU Idle
    if (( selected == -1 ))
    then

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

        # Store Idle block
        Gantt_Process[g]="Idle"
        Gantt_Start[g]=$current_time
        Gantt_End[g]=$next_arrival
        g=$((g + 1))

        current_time=$next_arrival

    else

        # Store process index
        Execution_Order[completed]=$selected

        # Store process start time using process index
        Start_Time[selected]=$current_time

        # Store Gantt block
        Gantt_Process[g]=${PID[selected]}
        Gantt_Start[g]=$current_time

        # Execute process
        current_time=$((current_time + BT[selected]))

        # Store completion time using process index
        CT[selected]=$current_time

        Gantt_End[g]=$current_time
        g=$((g + 1))

        # Mark process as completed
        Done[selected]=1
        completed=$((completed + 1))

    fi

done
