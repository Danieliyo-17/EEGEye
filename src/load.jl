"""
    load_eeg(path::AbstractString) -> DataFrame

Read the UCI "EEG Eye State" ARFF file and return a DataFrame with the
14 EEG channel columns (Float64) and the label column `eyeDetection`
(Int: 0 = eyes open, 1 = eyes closed).
"""
function load_eeg(path::AbstractString)
    isfile(path) || throw(ArgumentError("File not found: $path"))

    colnames = String[]                # names from the @ATTRIBUTE lines
    rows = Vector{Vector{Float64}}()   # one vector of numbers per data line
    in_data = false                    # becomes true after the @DATA line

    for raw in eachline(path)
        line = strip(raw)
        # skip empty lines and comments (ARFF comments start with %)
        (isempty(line) || startswith(line, "%")) && continue

        if !in_data
            word = lowercase(first(split(line)))
            if word == "@attribute"
                push!(colnames, String(split(line)[2]))
            elseif word == "@data"
                in_data = true
            end
        else
            values = parse.(Float64, split(line, ','))
            length(values) == length(colnames) || throw(ArgumentError(
                "A row has $(length(values)) values but $(length(colnames)) columns were declared"))
            push!(rows, values)
        end
    end

    isempty(rows) && throw(ArgumentError("No data rows found in $path"))

    # stack the rows into a matrix (one row per sample) and build the table
    matrix = permutedims(reduce(hcat, rows))
    df = DataFrame(matrix, colnames)
    df.eyeDetection = Int.(df.eyeDetection)   # labels as whole numbers
    return df
end