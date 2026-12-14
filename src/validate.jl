"Names of the 14 EEG channels in the UCI EEG Eye State dataset, in file order."
const EEG_CHANNELS = ["AF3", "F7", "F3", "FC5", "T7", "P7", "O1",
                      "O2", "P8", "T8", "FC6", "F4", "F8", "AF4"]

"Name of the label column (0 = eyes open, 1 = eyes closed)."
const LABEL_COLUMN = "eyeDetection"

"""
    find_spikes(df; threshold = 20.0) -> Vector{Int}

Return the row numbers where at least one EEG channel is further than
`threshold` median absolute deviations (MAD) away from that channel's median.
"""
function find_spikes(df::AbstractDataFrame; threshold::Real = 20.0)
    bad_rows = Int[]
    for ch in EEG_CHANNELS
        x = df[!, ch]
        med = median(x)                 # the "typical" value of this channel
        mad = median(abs.(x .- med))    # the "typical" distance from it
        mad == 0 && continue            # flat channel: nothing to compare against
        for i in eachindex(x)
            if abs(x[i] - med) > threshold * mad
                push!(bad_rows, i)
            end
        end
    end
    return sort(unique(bad_rows))
end

"""
    validate_eeg(df; spike_threshold = 20.0) -> NamedTuple

Check that `df` looks like the EEG Eye State data.

Throws an `ArgumentError` if the data is unusable:
expected columns are absent, values are missing/NaN, or labels are not 0/1.

Otherwise returns a report `(n_rows, spike_rows)` where `spike_rows` are rows
with suspicious extreme values (see `find_spikes`).
"""
function validate_eeg(df::AbstractDataFrame; spike_threshold::Real = 20.0)
    expected = vcat(EEG_CHANNELS, LABEL_COLUMN)

    # 1. all expected columns are there
    absent = setdiff(expected, names(df))
    isempty(absent) || throw(ArgumentError("Missing columns: $(join(absent, ", "))"))

    # 2. no missing or NaN values
    for col in expected
        n_bad = count(v -> ismissing(v) || (v isa AbstractFloat && isnan(v)), df[!, col])
        n_bad == 0 || throw(ArgumentError("Column $col has $n_bad missing/NaN values"))
    end

    # 3. labels are only 0 or 1
    wrong_labels = setdiff(unique(df[!, LABEL_COLUMN]), [0, 1])
    isempty(wrong_labels) || throw(ArgumentError("Labels must be 0 or 1, found: $wrong_labels"))

    # 4. report suspicious spikes (we do not remove them here)
    return (n_rows = nrow(df), spike_rows = find_spikes(df; threshold = spike_threshold))
end