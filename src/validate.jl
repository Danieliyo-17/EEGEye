# Names of the 14 EEG channels, in the same order as in the file
const EEG_CHANNELS = ["AF3", "F7", "F3", "FC5", "T7", "P7", "O1",
                "O2", "P8", "T8", "FC6", "F4", "F8", "AF4"]

"""
    find_spikes(df; threshold=20)

Return the rows where some channel is more than `threshold` MADs
(median absolute deviations) away from the median of that channel.
"""
function find_spikes(df; threshold=20)
    spike_rows = Int[]

    for channel in EEG_CHANNELS
        x = df[:, channel]
        m = median(x)                  # typical value of this channel
        mad = median(abs.(x .- m))     # typical distance from the median

        for i in 1:length(x)
            if abs(x[i] - m) > threshold * mad
                if !(i in spike_rows)  # do not add the same row twice
                    push!(spike_rows, i)
                end
            end
        end
    end

    return sort(spike_rows)
end

"""
    validate_eeg(df; spike_threshold=20)

Check the data. Stops with an error if a column is missing, a value is
missing/NaN, or a label is not 0 or 1. Otherwise returns the spike rows.
"""
function validate_eeg(df; spike_threshold=20)
    # 1. all columns are there
    for name in [EEG_CHANNELS; "eyeDetection"]
        if !(name in names(df))
            error("Column $name is missing")
        end
    end

    # 2. no missing values
    for name in [EEG_CHANNELS; "eyeDetection"]
        for value in df[:, name]
            if ismissing(value) || isnan(value)
                error("Column $name has a missing value")
            end
        end
    end

    # 3. labels are only 0 or 1
    for label in df.eyeDetection
        if label != 0 && label != 1
            error("Label $label is not 0 or 1")
        end
    end

    # 4. spikes are only reported, not removed
    return find_spikes(df; threshold=spike_threshold)
end