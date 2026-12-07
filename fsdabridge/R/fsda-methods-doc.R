# Standalone help pages for each FSDA$<method>, so `?LXS` (etc.) works
# without the `FSDA$` prefix. @usage NULL because the real call is
# `fsda$LXS(...)`, not a bare `LXS(...)` function -- there is nothing for
# roxygen2 to generate a usage line from, and the true signature is already
# documented on `?FSDA`.

#' Least Median / Least Trimmed Squares regression (FSDA `LXS`)
#'
#' Called as `fsda$LXS(...)` on an [FSDA] object; documented here separately
#' so `?LXS` also finds it. See `?FSDA` for the full argument list.
#'
#' @param y Response, n x 1 matrix.
#' @param X Predictors, n x p matrix (without the column of ones).
#' @param intercept Include a constant term. FSDA default: `TRUE`.
#' @param nsamp Number of subsamples, or a matrix of subsets; 0 = all subsets.
#'   FSDA default: `min(3000, choose(n, p))`.
#' @param h Number of observations that determine the estimator.
#'   FSDA default: `floor(0.5 * (n + p + 1))`.
#' @param bdp Breakdown point. FSDA default: `1 - h / n`.
#' @param lms 1 = LMS, 2 = fast LTS, other = LTS without concentration steps;
#'   or a structure of LTS settings. FSDA default: 1.
#' @param rew Return the reweighted estimator. FSDA default: `FALSE`.
#' @param plots 1 = plot robust residuals against index number. FSDA default: 0.
#' @param nocheck Skip the checks on `y` and `X`. FSDA default: `FALSE`.
#' @param nomes Suppress the estimated-time message. FSDA default: `FALSE`.
#' @param conflev Confidence level to declare outliers. FSDA default: 0.975.
#' @param conflevrew Confidence level for the reweighting step.
#'   FSDA default: `conflev`.
#' @param msg Display messages. FSDA default: 1.
#' @param yxsave Save `y` and `X` in the output. FSDA default: 0.
#' @param bonflevoutX Bonferroni level to exclude remote units in the X space
#'   from the subsets. FSDA default: empty (no check).
#' @param SmallSampleCor Small sample correction for the reweighting step (0-4).
#'   FSDA default: 0.
#' @return FSDA's `out` structure, as a named list.
#' @name LXS
#' @usage NULL
NULL

#' Monitor several quantities at each step of the forward search (FSDA `FSReda`)
#'
#' Called as `fsda$FSReda(...)` on an [FSDA] object; documented here
#' separately so `?FSReda` also finds it. See `?FSDA` for the full argument
#' list.
#'
#' @param y Response, n x 1 matrix.
#' @param X Predictors, n x p matrix (without the column of ones).
#' @param bsb List of units forming the initial subset. Unlike the other
#'   arguments, MATLAB requires this one to always be passed; `0` (the
#'   default) means a random start of p units.
#' @param conflev Confidence levels for the confidence intervals of beta
#'   and sigma2. FSDA default: `c(0.95, 0.99)`.
#' @param init Search initialization step. FSDA default: `p + 1` if
#'   `n < 40`, else `min(3 * p + 1, floor(0.5 * (n + p + 1)))`.
#' @param intercept Include a constant term. FSDA default: `TRUE`.
#' @param nocheck Skip the checks on `y` and `X`. FSDA default: `FALSE`.
#' @param tstat `'trad'` or `'scal'` (rescaled) t-statistics to monitor.
#'   FSDA default: `'scal'`.
#' @param wREML Compute REML weights for the units excluded at each step.
#'   FSDA default: `FALSE`.
#' @return FSDA's `out` structure, as a named list.
#' @name FSReda
#' @usage NULL
NULL

#' Forward search in linear regression for outlier detection (FSDA `FSR`)
#'
#' Called as `fsda$FSR(...)` on an [FSDA] object; documented here separately
#' so `?FSR` also finds it. See `?FSDA` for the full argument list.
#'
#' @param y Response, n x 1 matrix.
#' @param X Predictors, n x p matrix (without the column of ones).
#' @param h Number of observations that determine the LTS/LMS estimator used
#'   to start the search. FSDA default: `floor(0.5 * (n + p + 1))`.
#' @param nsamp Number of subsamples for the initial robust fit; 0 = all
#'   subsets. FSDA default: all subsets if fewer than 1000, otherwise 1000.
#' @param lms Initialisation: 1 = LMS, 2 = LTS with concentration steps,
#'   other scalar = LTS without; a vector of unit numbers starts the search
#'   from those units. FSDA default: 1.
#' @param plots 1 = minimum deletion residual plot with envelopes plus the
#'   yX plot with outliers highlighted; 2 = also the intermediate envelope
#'   plots; 0 = no plots. FSDA default: 1.
#' @param init Step where monitoring of exceedances starts.
#'   FSDA default: `p + 1` if n < 40, else `min(3 * p + 1, floor(0.5 * (n + p + 1)))`.
#' @param labeladd `"1"` adds outlier labels to the yX plot. FSDA default: `""`.
#' @param bivarfit Superimpose bivariate least squares lines on the yX plot
#'   (`"1"`, `"2"`, `"i1"`, ...). FSDA default: `""`.
#' @param multivarfit Superimpose multivariate least squares lines on the
#'   yX plot (`"1"` or `"2"`). FSDA default: `""`.
#' @param xlim Two-element vector for the x axis of the mdr plot.
#' @param ylim Two-element vector for the y axis of the mdr plot.
#' @param nameX Character vector of labels for the predictors.
#' @param namey Label for the response.
#' @param msg Print the step where the signal took place. FSDA default: `TRUE`.
#' @param nocheck Skip the checks on `y` and `X`. FSDA default: `FALSE`.
#' @param intercept Include a constant term. FSDA default: `TRUE`.
#' @param bonflev Bonferroni-based stopping rule for strongly non-normal data
#'   (e.g. 0.99). FSDA default: empty (consecutive-exceedance rule).
#' @param bsbmfullrank If a subset gives a singular X, force those units to
#'   enter at the end of the search. FSDA default: `TRUE`.
#' @param threshoutX Bound the effect of high-leverage units; 1 switches it on.
#'   FSDA default: empty.
#' @param weak Use the 'weak' decision rule to flag outliers. FSDA default: `FALSE`.
#' @param tag Tags for the plots created.
#' @return FSDA's `out` structure, as a named list (`ListOut` holds the
#'   outliers, `mdr` the minimum deletion residual monitoring).
#' @name FSR
#' @usage NULL
NULL

#' Plot of the monitoring of residuals along the search (FSDA `resfwdplot`)
#'
#' Called as `fsda$resfwdplot(...)` on an [FSDA] object; documented here
#' separately so `?resfwdplot` also finds it. See `?FSDA` for the full
#' argument list. Produces a MATLAB figure and returns nothing.
#'
#' @param out Output of `FSReda` (only `RES` is strictly needed; `Un` too
#'   when `datatooltip` is on).
#' @param datatooltip Interactive clicking on the plot. FSDA default: 1.
#' @param label Row labels for the units.
#' @param nameX Labels of the predictors.
#' @param namey Label of the response.
#' @param msg Display the options used.
#' @param tag Plot tag. FSDA default: `"pl_resfwd"`.
#' @param standard Appearance of the plot: axis limits, labels and their
#'   font size, colour of the lines (list, as in FSDA `resfwdplot`).
#' @param fground Trajectories in the foreground (list).
#' @param bground Trajectories in the background (list).
#' @param databrush Interactive mouse brushing: a scalar or a list with
#'   the options of FSDA `selectdataFS`, e.g.
#'   `list(selectionmode = "Rect", persist = "on")`.
#' @param corres `TRUE` adds a 3 panel plot with the correlations of
#'   adjacent residuals.
#' @param movieLength Length of the movie, in seconds.
#' @return Invisibly `NULL`.
#' @name resfwdplot
#' @usage NULL
NULL

#' Plot of the minimum deletion residual along the search (FSDA `mdrplot`)
#'
#' Called as `fsda$mdrplot(...)` on an [FSDA] object; documented here
#' separately so `?mdrplot` also finds it. See `?FSDA` for the full
#' argument list. Produces a MATLAB figure and returns nothing.
#'
#' @param out Output of `FSReda`.
#' @param quant Quantiles for which envelopes are drawn.
#' @param sign 1 = mdr with sign.
#' @param mplus1 1 = also plot the (m+1)th order statistic.
#' @param envm Sample size used to draw the envelopes.
#' @param ncoord `TRUE` if `out$mdr` is in normal coordinates.
#' @param xlimx Two-element vector, min and max of the x axis.
#' @param ylimy Two-element vector, min and max of the y axis.
#' @param lwd Line width of the curve.
#' @param lwdenv Line width of the envelopes.
#' @param FontSize Size of the axes labels.
#' @param SizeAxesNum Size of the axes numbers.
#' @param tag Plot tag. FSDA default: `"pl_mdr"`.
#' @param datatooltip Interactive clicking on the plot.
#' @param databrush Interactive mouse brushing.
#' @param titl Main title.
#' @param labx Label of the x axis.
#' @param laby Label of the y axis.
#' @param nameX Labels of the predictors.
#' @param namey Label of the response.
#' @param label Row labels for the units.
#' @return Invisibly `NULL`.
#' @name mdrplot
#' @usage NULL
NULL

#' Plot of the trajectories of leverage along the search (FSDA `levfwdplot`)
#'
#' Called as `fsda$levfwdplot(...)` on an [FSDA] object; documented here
#' separately so `?levfwdplot` also finds it. See `?FSDA` for the full
#' argument list. Produces a MATLAB figure and returns nothing.
#'
#' @param out Output of `FSReda`.
#' @param standard Structure controlling the appearance of the plot.
#' @param fground Structure controlling the trajectories in foreground.
#' @param bground Structure controlling the trajectories in background.
#' @param xground Trajectories to highlight in connection with the x axis.
#' @param tag Plot tag. FSDA default: `"pl_levfwd"`.
#' @param datatooltip Interactive clicking on the plot. FSDA default: 1.
#' @param label Row labels for the units.
#' @param databrush Interactive mouse brushing.
#' @param nameX Labels of the predictors.
#' @param namey Label of the response.
#' @param msg Display the options used.
#' @return Invisibly `NULL`.
#' @name levfwdplot
#' @usage NULL
NULL

#' Plot of regression residuals against index number (FSDA `resindexplot`)
#'
#' Called as `fsda$resindexplot(...)` on an [FSDA] object; documented here
#' separately so `?resindexplot` also finds it. See `?FSDA` for the full
#' argument list. Produces a MATLAB figure and returns nothing.
#'
#' @param residuals Vector of residuals, or a fitted structure that
#'   contains them (e.g. the output of `LXS` or `FSR`).
#' @param h Axes handle where the plot is drawn.
#' @param x Values for the x axis instead of the index number.
#' @param labx Label of the x axis.
#' @param laby Label of the y axis.
#' @param numlab Number of points to identify in the plot.
#' @param conflev Confidence level of the horizontal bands.
#'   FSDA default: 0.975.
#' @param title Title of the plot.
#' @param FontSize Size of the axes labels.
#' @param SizeAxesNum Size of the axes numbers.
#' @param xlimx Two-element vector, min and max of the x axis.
#' @param ylimy Two-element vector, min and max of the y axis.
#' @param lwdenv Line width of the bands.
#' @param MarkerSize Size of the markers, in points.
#' @param MarkerFaceColor Fill colour of the markers.
#' @param databrush Interactive mouse brushing.
#' @param tag Plot tag. FSDA default: `"pl_resindex"`.
#' @param nameX Labels of the predictors.
#' @param namey Label of the response.
#' @return Invisibly `NULL`.
#' @name resindexplot
#' @usage NULL
NULL

#' Scatterplot matrix with histograms or boxplots on the diagonal (FSDA `spmplot`)
#'
#' Called as `fsda$spmplot(...)` on an [FSDA] object; documented here
#' separately so `?spmplot` also finds it. See `?FSDA` for the full
#' argument list. Produces a MATLAB figure and returns nothing.
#'
#' @param Y Data matrix, n x v.
#' @param group Grouping variable, vector with n elements.
#' @param plo Names, labels, colours and marker types.
#' @param subsize x axis control in `malfwdplot` (used when brushing).
#' @param selstep Position of the labels of brushed units in `malfwdplot`.
#' @param selunit Unit labelling.
#' @param datatooltip Interactive clicking on the plot.
#' @param nameY Names of the variables.
#' @param nameYrot Angle, in degrees, of the variable labels.
#' @param nameYlength Maximum length of the variable labels.
#' @param dispopt What to put on the main diagonal: `"hist"` or `"box"`.
#'   FSDA default: `"hist"`.
#' @param databrush Interactive mouse brushing.
#' @param tag Plot tag. FSDA default: `"pl_spm"`.
#' @param overlay What to superimpose on the panels off the main diagonal.
#' @param undock Panels to undock and show separately.
#' @param colorBackground Colour the background of each scatter.
#' @param typespm Type of scatterplot matrix. FSDA default: `"full"`.
#' @param order Order of the variables in the matrix.
#' @return Invisibly `NULL`.
#' @name spmplot
#' @usage NULL
NULL

#' Scatterplots of y against each variable of X (FSDA `yXplot`)
#'
#' Called as `fsda$yXplot(...)` on an [FSDA] object; documented here
#' separately so `?yXplot` also finds it. See `?FSDA` for the full
#' argument list. Produces a MATLAB figure and returns nothing.
#'
#' @param y Response variable, vector with n elements.
#' @param X Explanatory variables, matrix n x p.
#' @param group Grouping variable, vector with n elements. It decides the
#'   marker and the colour of each point.
#' @param plo Names, labels, colours and marker types: `1` to show the
#'   names, or a list with the fields described in FSDA `yXplot`.
#' @param subsize x axis control in `resfwdplot` (used when brushing).
#' @param selstep Position of the labels of brushed units in `resfwdplot`.
#' @param selunit Unit labelling.
#' @param tag Plot tag. FSDA default: `"pl_yX"`.
#' @param namey Label of the response.
#' @param nameX Labels of the predictors, one per column of X.
#' @param xlimx Two-element vector, min and max of the x axis.
#' @param ylimy Two-element vector, min and max of the y axis.
#' @param datatooltip Interactive clicking on the plot.
#' @param databrush Interactive mouse brushing.
#' @return Invisibly `NULL`.
#' @name yXplot
#' @usage NULL
NULL
