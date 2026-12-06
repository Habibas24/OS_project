
#!/bin/bash

# =====================================================
# Part 4: Gantt Chart Module
# CPU Scheduling Simulation
# =====================================================
#
# Inputs (from Part 2):
#   Gantt_Process[]
#   Gantt_Start[]
#   Gantt_End[]
#   g
#
# Objective:
#   Display the CPU execution timeline
#   Show process blocks and Idle periods
# =====================================================


display_gantt()
{

    # Check if Gantt data exists
    if (( g <= 0 ))
    then
        echo "Error: No Gantt Chart data available!"
        return 1
    fi


    # Display title
    echo ""
    echo "=============================================="
    echo "              CPU GANTT CHART"
    echo "=============================================="


    # ---------------------------------------------
    # Step 1: Display Gantt Chart Blocks
    # ---------------------------------------------

    # Find the maximum block duration
    max_duration=0

    for ((i=0; i<g; i++))
    do
        duration=$(( Gantt_End[i] - Gantt_Start[i] ))

        if (( duration > max_duration ))
        then
            max_duration=$duration
        fi
    done


    # Draw top border
    for ((i=0; i<g; i++))
    do
        duration=$(( Gantt_End[i] - Gantt_Start[i] ))

        width=$(( duration * 20 / max_duration ))

        # Ensure enough space for the process name
        name_length=${#Gantt_Process[i]}

        if (( width < name_length + 2 ))
        then
            width=$(( name_length + 2 ))
        fi

        # Limit the block width
        if (( width > 30 ))
        then
            width=30
        fi

        printf "+"
        printf '%*s' "$width" '' | tr ' ' '-'
    done

    echo "+"


    # Draw process names
    for ((i=0; i<g; i++))
    do
        duration=$(( Gantt_End[i] - Gantt_Start[i] ))

        width=$(( duration * 20 / max_duration ))

        name_length=${#Gantt_Process[i]}

        if (( width < name_length + 2 ))
        then
            width=$(( name_length + 2 ))
        fi

        if (( width > 30 ))
        then
            width=30
        fi

        padding=$(( (width - name_length) / 2 ))

        printf "|"
        printf '%*s' "$padding" ''
        printf "%s" "${Gantt_Process[i]}"

        remaining=$(( width - padding - name_length ))

        printf '%*s' "$remaining" ''
    done

    echo "|"


    # Draw bottom border
    for ((i=0; i<g; i++))
    do
        duration=$(( Gantt_End[i] - Gantt_Start[i] ))

        width=$(( duration * 20 / max_duration ))

        name_length=${#Gantt_Process[i]}

        if (( width < name_length + 2 ))
        then
            width=$(( name_length + 2 ))
        fi

        if (( width > 30 ))
        then
            width=30
        fi

        printf "+"
        printf '%*s' "$width" '' | tr ' ' '-'
    done

    echo "+"


    # ---------------------------------------------
    # Step 2: Display Timeline
    # ---------------------------------------------

    printf "\nTimeline: "

    for ((i=0; i<g; i++))
    do
        printf "%s" "${Gantt_Start[i]}"

        if (( i == g-1 ))
        then
            printf " -> %s" "${Gantt_End[i]}"
        else
            printf " -> "
        fi
    done

    echo ""


    # ---------------------------------------------
    # Step 3: Display Block Information
    # ---------------------------------------------

    echo ""
    echo "========== Gantt Block Details =========="

    printf "%-12s %-15s %-15s %-12s\n" \
    "Process" "Start Time" "End Time" "Duration"

    for ((i=0; i<g; i++))
    do
        duration=$(( Gantt_End[i] - Gantt_Start[i] ))

        printf "%-12s %-15s %-15s %-12s\n" \
        "${Gantt_Process[i]}" \
        "${Gantt_Start[i]}" \
        "${Gantt_End[i]}" \
        "$duration"
    done

    echo "=========================================="

    echo "Gantt Chart displayed successfully!"

}


# End of Gantt Chart Module

