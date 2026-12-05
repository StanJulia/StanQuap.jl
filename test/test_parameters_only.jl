using StanQuap, CSV, DataFrames, Statistics, Test

@testset "stan_parameter_names" begin
    model = "
    data { int N; vector[N] x; }
    parameters {
        real a;                               // intercept
        vector<lower=-10, upper=10>[2] b;
        array[3] real<lower=0> s;
        /* block comment; with a semicolon */
        cholesky_factor_corr[2] L;
        real<lower=0> sigma;
    }
    transformed parameters { real t = a + 1; }
    model { a ~ normal(0, 1); }
    generated quantities { vector[N] mu = a + b[1] * x; }
    "
    @test StanQuap.stan_parameter_names(model) == ["a", "b", "s", "L", "sigma"]
    @test isempty(StanQuap.stan_parameter_names("model { }"))
end

@testset "quap ignores generated quantities" begin
    df = CSV.read(joinpath(@__DIR__, "..", "data", "Howell1.csv"), DataFrame)
    df = filter(row -> row[:age] >= 18, df)
    x = (df.weight .- mean(df.weight)) ./ std(df.weight)

    # `mu` is an exact linear function of `a` and `b`; before restricting quap
    # to the parameters, the covariance over all columns was singular.
    model = "
    data {
      int N;
      vector[N] x;
      vector[N] h;
    }
    parameters {
      real a;
      real b;
      real<lower=0> sigma;
    }
    model {
      a ~ normal(178, 20);
      b ~ normal(0, 10);
      sigma ~ exponential(1);
      h ~ normal(a + b * x, sigma);
    }
    generated quantities {
      vector[N] mu = a + b * x;
    }
    "
    data = (N = length(x), x = x, h = df.height)
    init = (a = 150.0, b = 1.0, sigma = 10.0)
    qm, sm, om = stan_quap("gq_quap", model; data, init)

    @test qm !== nothing
    @test sort(qm.params) == [:a, :b, :sigma]
    @test size(qm.vcov) == (3, 3)
    @test isapprox(qm.coef.a, mean(df.height); atol = 1.0)
    # The full sample output still contains the generated quantities
    @test "mu.1" in names(read_samples(sm, :dataframe))
end
