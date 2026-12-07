# One test block per FSDA method. Copy a block for each new function.

test_that("LXS: same numbers as MATLAB's LXS", {
  L = live_fsda(); f = L$fsda
  f$eval_m("rng(1)", nargout = 0)
  r = f$LXS(L$y, L$X, nsamp = 100, plots = 0, msg = 0)
  f$eval_m("rng(1)", nargout = 0)
  expect_matches_matlab(f, r, "LXS(y, X, 'nsamp', 100, 'plots', 0, 'msg', 0)")
})

test_that("resindexplot: opens a figure, and a vector of names is accepted", {
  L = live_fsda(); f = L$fsda
  fit = f$LXS(L$y, L$X, nsamp = 100, plots = 0, msg = 0)
  expect_plot_made(f, f$resindexplot(fit$residuals, conflev = 0.99))
  expect_no_error(f$resindexplot(fit$residuals, nameX = c("lot size", "bedrooms")))
})

test_that("spmplot: opens a figure", {
  L = live_fsda(); f = L$fsda
  expect_plot_made(f, f$spmplot(L$data[, 1:5]))
})

test_that("call(): a NULL positional argument is an error, not a silent shift", {
  L = live_fsda(); f = L$fsda
  expect_error(f$call("LXS", L$y, NULL), "NULL passed as positional")
})

test_that("yXplot: opens a figure, names and groups are accepted", {
  L = live_fsda(); f = L$fsda
  y = matrix(L$y, ncol = 1)   # a plain R vector reaches MATLAB as a row: see docs/PHASE_1.md, section 6
  expect_plot_made(f, f$yXplot(y, L$X[, 1:2]))
  expect_no_error(f$yXplot(y, L$X[, 1:2], nameX = c("lot size", "bedrooms"),
                           namey = "price"))
  expect_no_error(f$yXplot(y, L$X[, 1:2], group = as.numeric(L$y > 80000),
                           plo = 1))
})

test_that("resfwdplot: standard, fground and corres options are accepted", {
  L = live_fsda(); f = L$fsda
  y = matrix(L$y, ncol = 1)   # a plain R vector reaches MATLAB as a row: see docs/PHASE_1.md, section 6
  st = f$LXS(y, L$X[, 1:2], nsamp = 100, plots = 0, msg = 0)
  out = f$FSReda(y, L$X[, 1:2], st$bs)
  expect_plot_made(f, f$resfwdplot(out, standard = list(SizeAxesNum = 14), tag = "t_std"))
  expect_no_error(f$resfwdplot(out, fground = list(flabstep = 10), tag = "t_fg"))
  expect_no_error(f$resfwdplot(out, corres = TRUE, tag = "t_corres"))
})
