# StanQuap.jl

Quadratic approximation of a Stan model's posterior, using
[StanOptimize.jl](https://github.com/StanJulia/StanOptimize.jl) for the mode and
[StanSample.jl](https://github.com/StanJulia/StanSample.jl) draws for the covariance.

It was created to simplify the use of quadratic approximations in
[StatisticalRethinking.jl](https://github.com/StatisticalRethinkingJulia),
with a plain Stan Language program, and is intended for learning purposes.

StanQuap needs a working [CmdStan](https://mc-stan.org/users/interfaces/cmdstan.html)
installation, set in `ENV["CMDSTAN"]` or `ENV["JULIA_CMDSTAN_HOME"]`.

## API

```@autodocs
Modules = [StanQuap]
```
