"""
    load_eeg(path)

Read the EEG Eye State `.arff` file and return it as a DataFrame
(14 EEG channels + the label column `eyeDetection`).
"""
function load_eeg(path)
    isfile(path) || error("File not found: $path")

    # An .arff file is a CSV file with a header on top.
    # Lines starting with @ATTRIBUTE give the column names,
    # and the numbers start on the line after @DATA.
    column_names = String[]
    data_start = 0
    line_number = 0

    for line in eachline(path)
        line_number += 1
        if startswith(line, "@ATTRIBUTE")
            words = split(line)            # "@ATTRIBUTE AF3 NUMERIC" -> ["@ATTRIBUTE", "AF3", "NUMERIC"]
            push!(column_names, words[2])
        end
        if startswith(line, "@DATA")
            data_start = line_number + 1
        end
    end

    data_start > 0 || error("No @DATA line found in $path")

    # Now CSV.jl reads the numbers, like in the course (Lecture 3)
    df = CSV.read(path, DataFrame; header=column_names, skipto=data_start)
    return df
end