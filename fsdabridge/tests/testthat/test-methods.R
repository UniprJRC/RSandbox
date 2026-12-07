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

test_that("mcd: returns the raw MCD structure", {
  L = live_fsda(); f = L$fsda
  Y = L$data[, 2:4]
  f$eval_m("Y = hprice(:,2:4); rng(1)", nargout = 0)
  out = f$mcd(Y, nsamp = 100, plots = 0, msg = 0)
  f$eval_m("rng(1)", nargout = 0)
  expect_matches_matlab(f, out, "mcd(Y, 'nsamp', 100, 'plots', 0, 'msg', 0)")
})

test_that("FSM: returns the multivariate forward-search result", {
  L = live_fsda(); f = L$fsda
  # columns 1:3: FSM itself fails in MATLAB on hprice(:,2:4)
  Y = L$data[, 1:3]
  f$eval_m("Y = hprice(:,1:3); rng(1)", nargout = 0)
  out = f$FSM(Y, plots = 0, msg = 0)
  f$eval_m("rng(1)", nargout = 0)
  expect_matches_matlab(f, out, "FSM(Y, 'plots', 0, 'msg', 0)")
})

test_that("FSMeda: returns exploratory forward-search monitoring", {
  L = live_fsda(); f = L$fsda
  Y = L$data[, 2:4]
  f$eval_m("Y = hprice(:,2:4); rng(1)", nargout = 0)
  out = f$FSMeda(Y, bsb = 0, plots = 0, msg = 0)
  f$eval_m("rng(1)", nargout = 0)
  # FSMeda returns a plain matrix, not a list: compare it directly
  expect_equal(out, f$eval_m("FSMeda(Y, 0, 'plots', 0, 'msg', 0)"))
})

test_that("Smult: returns the multivariate S-estimator structure", {
  L = live_fsda(); f = L$fsda
  Y = L$data[, 2:4]
  f$eval_m("Y = hprice(:,2:4); rng(1)", nargout = 0)
  out = f$Smult(Y, nsamp = 100, plots = 0, msg = 0)
  f$eval_m("rng(1)", nargout = 0)
  expect_matches_matlab(f, out, "Smult(Y, 'nsamp', 100, 'plots', 0, 'msg', 0)")
})

test_that("MMmult: returns the multivariate MM-estimator structure", {
  L = live_fsda(); f = L$fsda
  Y = L$data[, 2:4]
  f$eval_m("Y = hprice(:,2:4); rng(1)", nargout = 0)
  out = f$MMmult(Y, Snsamp = 100, plots = 0, Smsg = 0)
  f$eval_m("rng(1)", nargout = 0)
  expect_matches_matlab(f, out, "MMmult(Y, 'Snsamp', 100, 'plots', 0, 'Smsg', 0)")
})

test_that("mve: returns the raw MVE structure", {
  L = live_fsda(); f = L$fsda
  Y = L$data[, 2:4]
  f$eval_m("Y = hprice(:,2:4); rng(1)", nargout = 0)
  out = f$mve(Y, nsamp = 100, plots = 0, msg = 0)
  f$eval_m("rng(1)", nargout = 0)
  expect_matches_matlab(f, out, "mve(Y, 'nsamp', 100, 'plots', 0, 'msg', 0)")
})

test_that("pcaFS: returns the PCA result structure without launching the app", {
  L = live_fsda(); f = L$fsda
  Y = L$data[, 2:4]
  f$eval_m("Y = hprice(:,2:4);", nargout = 0)
  out = f$pcaFS(Y, biplot = 0, plots = 0, dispresults = FALSE)
  expect_matches_matlab(f, out, "pcaFS(Y, 'biplot', 0, 'plots', 0, 'dispresults', false)")
})

test_that("FSMmmd: returns the minimum Mahalanobis-distance monitoring matrix", {
  L = live_fsda(); f = L$fsda
  Y = L$data[, 2:4]
  f$eval_m("Y = hprice(:,2:4); rng(1)", nargout = 0)
  out = f$FSMmmd(Y, bsb = 0, plots = 0, msg = 0)
  f$eval_m("rng(1)", nargout = 0)
  expected = f$eval_m("FSMmmd(Y, 0, 'plots', 0, 'msg', 0)")
  expect_equal(out, expected, tolerance = 1e-9)
})
