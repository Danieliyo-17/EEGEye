using EEGEye
using DataFrames
using Test

# A tiny fake dataset: 10 samples, every channel has the values 4001, 4002, ..., 4010
function fake_eeg()
    df = DataFrame()
    for channel in EEG_CHANNELS
        df[!, channel] = collect(4001.0:4010.0)
    end
    df[!, "eyeDetection"] = [0, 0, 0, 1, 1, 1, 1, 0, 0, 0]
    return df
end

# Write the fake dataset to a file with the same layout as the real .arff file
function write_arff(path, df)
    io = open(path, "w")
    println(io, "@RELATION test")
    for channel in EEG_CHANNELS
        println(io, "@ATTRIBUTE $channel NUMERIC")
    end
    println(io, "@ATTRIBUTE eyeDetection {0,1}")
    println(io, "@DATA")
    for i in 1:nrow(df)
        values = [df[i, channel] for channel in EEG_CHANNELS]
        println(io, join(values, ","), ",", df.eyeDetection[i])
    end
    close(io)
end

@testset "EEGEye.jl" begin
    df = fake_eeg()

    @testset "load_eeg" begin
        path = tempname() * ".arff"
        write_arff(path, df)
        loaded = load_eeg(path)
        @test size(loaded) == (10, 15)
        @test names(loaded) == [EEG_CHANNELS; "eyeDetection"]
        @test loaded.AF3 == df.AF3
        @test loaded.eyeDetection == df.eyeDetection
        @test_throws ErrorException load_eeg("does_not_exist.arff")
        rm(path)
    end

    @testset "validate_eeg" begin
        @test validate_eeg(df) == []             # clean data: no spikes

        bad = copy(df)
        bad.eyeDetection[1] = 2                  # label that is not 0 or 1
        @test_throws ErrorException validate_eeg(bad)

        bad = df[:, 2:end]                       # column AF3 is missing
        @test_throws ErrorException validate_eeg(bad)

        bad = copy(df)
        bad.F7[3] = NaN                          # a missing value
        @test_throws ErrorException validate_eeg(bad)

        spiky = copy(df)
        spiky.AF3[5] = 100000.0                  # one huge spike in row 5
        @test find_spikes(spiky) == [5]
        @test validate_eeg(spiky) == [5]
    end

    @testset "statistics" begin
        @test eye_state_counts(df) == (open=6, closed=4)
        @test duration_seconds(df; fs=2) == 5.0  # 10 samples at 2 per second
        @test count_state_changes(df) == 2

        stats = channel_stats(df)
        @test nrow(stats) == 14
        @test stats.mean[1] == 4005.5            # mean of 4001..4010
        @test channel_stats(df; exclude_rows=[10]).max[1] == 4009.0
    end
end