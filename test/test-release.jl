# SPDX-FileCopyrightText: 2026 Bart van de Lint
# SPDX-License-Identifier: MIT

using Test

"""
    run_release(options...; version="1.2.0", branch_status="ahead")

Run a copy of `bin/release` in an empty folder against a stand-in for `gh`, and return its
exit code, its output and the comment it posted. `version` is the one in `Project.toml`,
`branch_status` how the default branch compares to the commit.
"""
function run_release(options...; version="1.2.0", branch_status="ahead")
    fake_gh = raw"""
        #!/bin/bash
        case "$*" in
            *comments*) printf '%s\n' "$@" > posted; echo "https://example.org/posted" ;;
            *Project.toml?ref=released*) printf 'version = "%s"\n' "$FAKE_VERSION" ;;
            *CHANGELOG.md?ref=released*)
                printf '%s\n' "## Demo v1.2.0" "" "- new" "" "- newer" "" \
                    "## Demo v1.1.0" "" "- old" ;;
            *compare/released...HEAD*) echo "$FAKE_BRANCH_STATUS" ;;
            *commits/given*|*commits/HEAD*) echo released ;;
            "api repos/{owner}/{repo} "*) echo "$GH_REPO" ;;
            *) echo "unexpected: gh $*" >&2; exit 1 ;;
        esac
        """
    dir = mktempdir()
    gh = joinpath(dir, "gh")
    write(gh, fake_gh)
    chmod(gh, 0o755)
    script = joinpath(dir, "release-copy")
    cp(joinpath(@__DIR__, "..", "bin", "release"), script)
    command = addenv(`bash $script --yes $options`,
        "PATH" => dir * ":" * ENV["PATH"], "GH_REPO" => "owner/Demo.jl",
        "FAKE_VERSION" => version, "FAKE_BRANCH_STATUS" => branch_status)
    output = IOBuffer()
    process = run(pipeline(ignorestatus(Cmd(command; dir));
        stdout=output, stderr=output))
    posted = joinpath(dir, "posted")
    comment = isfile(posted) ? read(posted, String) : ""
    return process.exitcode, String(take!(output)), comment
end

if !Sys.iswindows()
    @testset "release registers $commit from outside the repository" for
            (commit, options) in ("the given commit" => ["--sha", "given"],
                                  "the default branch's head" => [])
        exitcode, output, comment = run_release(options...)
        @test exitcode == 0
        @test contains(output, "Posted: https://example.org/posted")
        @test contains(comment, "repos/owner/Demo.jl/commits/released/comments")
        @test contains(comment,
            "@JuliaRegistrator register\n\nRelease notes:\n\n- new\n\n- newer\n")
        @test !contains(comment, "- old")
    end

    @testset "release refuses a commit the default branch lacks ($status)" for status in
            ("behind", "diverged")
        exitcode, output, comment = run_release("--sha", "given"; branch_status=status)
        @test exitcode == 1
        @test contains(output, "not on the default branch")
        @test isempty(comment)
    end

    @testset "release refuses a version the changelog does not open with" begin
        exitcode, output, comment = run_release("--sha", "given"; version="1.3.0")
        @test exitcode == 1
        @test contains(output, "Version mismatch")
        @test isempty(comment)
    end
end
nothing
