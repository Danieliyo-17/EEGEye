"Sampling rate of the Emotiv EPOC headset in Hz (samples per second)."
const DEFAULT_FS = 128

"""
    eye_state_counts(df) -> NamedTuple

Number of samples with eyes open (label 0) and eyes closed (label 1).
"""
function eye_state_counts(df::AbstractDataFrame)
    labels = df[!, LABEL_COLUMN]
    return (open = count(==(0), labels), closed = count(==(1), labels))
end

"""
    dataset_summary(df; fs = DEFAULT_FS) -> NamedTuple

Overview of the recording: number of samples, open/closed counts and
fractions, duration in seconds, and how often the eye state changes.
"""
function dataset_summary(df::AbstractDataFrame; fs::Real = DEFAULT_FS)
    n = nrow(df)
    counts = eye_state_counts(df)
    labels = df[!, LABEL_COLUMN]
    n_changes = count(i -> labels[i] != labels[i-1], 2:n)
    return (n_samples       = n,
            n_open          = counts.open,
            n_closed        = counts.closed,
            fraction_closed = counts.closed / n,
            duration_s      = n / fs,
            n_state_changes = n_changes)
end

"""
    channel_stats(df; exclude_rows = Int[]) -> DataFrame

Mean, standard deviation, minimum and maximum of every EEG channel.
Rows listed in `exclude_rows` (e.g. `validate_eeg(df).spike_rows`) are left out.
"""
function channel_stats(df::AbstractDataFrame; exclude_rows = Int[])
    keep = setdiff(1:nrow(df), exclude_rows)
    means = [mean(df[keep, ch]) for ch in EEG_CHANNELS]
    stds  = [std(df[keep, ch]) for ch in EEG_CHANNELS]
    mins  = [minimum(df[keep, ch]) for ch in EEG_CHANNELS]
    maxs  = [maximum(df[keep, ch]) for ch in EEG_CHANNELS]
    return DataFrame(channel = EEG_CHANNELS, mean = means, std = stds,
                     min = mins, max = maxs)
end