# SPDX-FileCopyrightText: 2026 Bart van de Lint
# SPDX-License-Identifier: MIT

using Test

"""
    run_release(dir; sha)

Run a copy of `bin/release` in the empty folder `dir` against a stand-in for `gh`, and
return its exit code, its output and the comment it posted.
"""
function run_release(dir; sha)
    fake_gh = raw"""
        #!/bin/bash
        case "$*" in
            "repo view"*) echo "no git remote points to a known host" >&2; exit 1 ;;
            *comments*) printf '%s\n' "$@" > posted; echo "https://example.org/posted" ;;
            *Project.toml?ref=released*) echo 'version = "1.2.0"' ;;
            *CHANGELOG.md?ref=released*)
                printf '%s\n' "## Demo v1.2.0" "" "- new" "" "## Demo v1.1.0" "" "- old" ;;
            *commits/released*) echo released ;;
            *commits/*) echo later ;;
            "api repos/{owner}/{repo} "*) echo "$GH_REPO" ;;
            *) echo "unexpected: gh $*" >&2; exit 1 ;;
        esac
        """
    gh = joinpath(dir, "gh")
    write(gh, fake_gh)
    chmod(gh, 0o755)
    script = cp(joinpath(@__DIR__, "..", "bin", "release"), joinpath(dir, "release-copy"))
    command = addenv(`bash $script --yes --sha $sha`,
        "PATH" => dir * ":" * ENV["PATH"], "GH_REPO" => "owner/Demo.jl")
    output = IOBuffer()
    process = run(pipeline(ignorestatus(Cmd(command; dir)); stdout=output, stderr=output))
    posted = joinpath(dir, "posted")
    comment = isfile(posted) ? read(posted, String) : ""
    return process.exitcode, String(take!(output)), comment
end

if !Sys.iswindows()
    @testset "release registers the given commit from outside the repository" begin
        exitcode, output, comment = mktempdir(dir -> run_release(dir; sha="released"))
        @test exitcode == 0
        @test contains(output, "Posted: https://example.org/posted")
        @test contains(comment, "repos/owner/Demo.jl/commits/released/comments")
        @test contains(comment, "@JuliaRegistrator register\n\nRelease notes:\n\n- new")
        @test !contains(comment, "- old")
    end
end
nothing
