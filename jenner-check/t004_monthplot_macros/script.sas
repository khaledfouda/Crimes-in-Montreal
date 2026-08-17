/* Adapted from src_sas/monthplot_MACROS.sas (khaledfouda/Crimes-in-Montreal),
   macros 1 and 2 of 5: subseries_template (a PROC TEMPLATE statgraph
   defining a spline-fit "subseries" plot) and subseries_plot (a small
   caller that renders that template via PROC SGRENDER for one month's
   slice of a time series). These are the two macros in the file that are
   fully self-contained (the remaining three build the composite cycle
   plot from images produced by this pair). The macro bodies themselves
   are unmodified from the original; below them is a small caller with an
   inline monthly crime-count series (in place of the repo's
   DataLib.crime_data / proc timeseries output) so the macros run exactly
   as the author wrote them. */

%macro subseries_template(
	x=,
	y=,
	ymin=,
	ymax=,
	size=/* image size */);
	proc template ;
		define statgraph subseries;
			dynamic linecolor;
			begingraph / pad=0px border=false opaque=false designwidth=&size designheight=&size;
			layout overlay / walldisplay=none xaxisopts=(display=none) yaxisopts=(display=none);
			modelband 'spline';
			pbsplineplot x=&x y=&y / clm='spline' nknots=10 lineattrs=(color=linecolor);
			referenceline y=eval(mean(&y)) / lineattrs=(color=linecolor);
			endlayout;
			endgraph;
		end;
	run;

%mend subseries_template;

*-----------------------------------------------------------------------------------------------------;
* 2. GENERATING THE SUBSERIES PLOTS ------;

%macro subseries_plot(symbol=, /* a name to given to the image file*/
	data=,
	moni=, /* month number */
	linecolor=/* line color to highlight the max/min */);
	ods graphics / reset imagename="&symbol";

	proc sgrender data=&data(where=(month=&moni)) template=subseries;
		dynamic linecolor="&linecolor";
	run;

%mend subseries_plot;

*-----------------------------------------------------------------------;
* Caller: a monthly Auto_theft count series across 4 Januaries, in place
of DataLib.crime_data run through proc timeseries in monthplot.sas.;

data ts_auto_theft;
	input month count date : yymmdd10.;
	format date yymmdd10.;
	datalines;
1 10 2015-01-15
1 12 2016-01-15
1 15 2017-01-15
1 20 2018-01-15
2 11 2015-02-15
2 13 2016-02-15
2 9 2017-02-15
2 22 2018-02-15
;
run;

%subseries_template(x=date, y=count, ymin=0, ymax=30, size=200px);
%subseries_plot(symbol=January, data=ts_auto_theft, moni=1, linecolor=black);
