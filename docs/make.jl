# see documentation at https://documenter.juliadocs.org/stable/

using Documenter, StanQuap

makedocs(
    modules = [StanQuap],
    format = Documenter.HTML(; prettyurls = get(ENV, "CI", nothing) == "true"),
    authors = "Rob J Goedman",
    sitename = "StanQuap.jl",
    pages = Any["Home" => "index.md"],
)

# Deploys to the gh-pages branch with the workflow's GITHUB_TOKEN.
deploydocs(
    repo = "github.com/StanJulia/StanQuap.jl.git",
    devbranch = "master",
    push_preview = true,
)
