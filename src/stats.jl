"""
    eye_state_counts(df)

Return the number of samples with eyes open (label 0) and eyes closed (label 1).
"""
function eye_state_counts(df)
    n_open = 0
    n_closed = 0
    for label in df.eyeDetection
        if label == 0
            n_open += 1
        elseif label == 1
            n_closed += 1
        else
            error("Label $label is not 0 or 1")
        end
    end
    return (open=n_open, closed=n_closed)
end

"""
    duration_seconds(df; fs=128)

Length of the recording in seconds. `fs` is the sampling rate
(the Emotiv headset records 128 samples per second).
"""
function duration_seconds(df; fs=128)
    return nrow(df) / fs
end

"""
    count_state_changes(df)

How many times the label switches between open and closed.
"""
function count_state_changes(df)
    labels = df.eyeDetection
    changes = 0
    for i in 2:length(labels)
        if labels[i] != labels[i-1]
            changes += 1
        end
    end
    return changes
end

"""
    channel_stats(df; exclude_rows=Int[])

Mean, standard deviation, minimum and maximum of every channel.
Rows in `exclude_rows` (for example the spike rows) are left out.
"""
function channel_stats(df; exclude_rows=Int[])
    # the rows we want to use
    keep = Int[]
    for i in 1:nrow(df)
        if !(i in exclude_rows)
            push!(keep, i)
        end
    end

    means = Float64[]
    stds = Float64[]
    mins = Float64[]
    maxs = Float64[]
    for channel in EEG_CHANNELS
        x = df[keep, channel]
        push!(means, mean(x))
        push!(stds, std(x))
        push!(mins, minimum(x))
        push!(maxs, maximum(x))
    end

    return DataFrame(channel=EEG_CHANNELS, mean=means, std=stds, min=mins, max=maxs)
end

"""
    print_summary(df; fs=128)

Print an overview of the dataset.
"""
function print_summary(df; fs=128)
    n_open, n_closed = eye_state_counts(df)
    n = nrow(df)
    println("Samples:         ", n)
    println("Eyes open (0):   ", n_open)
    println("Eyes closed (1): ", n_closed)
    println("Fraction closed: ", round(n_closed / n; digits=3))
    println("Duration:        ", round(duration_seconds(df; fs=fs); digits=1), " s")
    println("State changes:   ", count_state_changes(df))
end