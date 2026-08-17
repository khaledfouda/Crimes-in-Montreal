/* Adapted from src_sas/timeseries_model.sas (khaledfouda/Crimes-in-Montreal),
   the %time_series_report macro (a PROC UCM unobserved-components model,
   with the ARIMA(2,0,2)(0,0,0)[12] order the author fit for the Fatal
   Crime category). The macro body is unmodified; below it is a caller
   supplying a small inline monthly Fatal_Crime count series in place of
   DataLib.crime_data run through proc timeseries (outsor in the original
   file), and dropping the ods printer / png-export options (which write
   to a hardcoded &print_dir) in favor of a plain ODS select of the two
   tables that matter for a compatibility check. */

data outsor;
	length category $25;
	input category $ date : yymmdd10. count @@;
	format date monyy7.;
	datalines;
Fatal_Crime 2015-01-01 1 Fatal_Crime 2015-02-01 2 Fatal_Crime 2015-03-01 0
Fatal_Crime 2015-04-01 1 Fatal_Crime 2015-05-01 3 Fatal_Crime 2015-06-01 1
Fatal_Crime 2015-07-01 2 Fatal_Crime 2015-08-01 1 Fatal_Crime 2015-09-01 0
Fatal_Crime 2015-10-01 2 Fatal_Crime 2015-11-01 1 Fatal_Crime 2015-12-01 3
Fatal_Crime 2016-01-01 1 Fatal_Crime 2016-02-01 2 Fatal_Crime 2016-03-01 1
Fatal_Crime 2016-04-01 2 Fatal_Crime 2016-05-01 3 Fatal_Crime 2016-06-01 1
Fatal_Crime 2016-07-01 2 Fatal_Crime 2016-08-01 2 Fatal_Crime 2016-09-01 1
Fatal_Crime 2016-10-01 3 Fatal_Crime 2016-11-01 2 Fatal_Crime 2016-12-01 4
;
run;

%MACRO time_series_report(categ, outfor, p=, q=1, sp=0, sq=0);
	ods select ParameterEstimates FitSummary;
	title "&categ";
	title2 'Time Series Fitting Analysis';
	title3 "ARIMA(&p,0,&q)(&sp,0,&sq)[12]";
	* 1. Armed Robbery:;

	proc ucm data=outsor;
		where category="&categ";
		id date interval=month;
		model count;
		irregular p=&p q=&q sp=&sp sq=&sq s=12 ;
		level variance=0  ;
		season length=12;
		estimate;
		forecast outfor=&outfor;
	run;

%mend time_series_report;

*---------------------------------------------------------;
%time_series_report(Fatal_Crime, ucm_fatal_crimes, p=2, q=2, sp=0, sq=0);

proc print data=ucm_fatal_crimes(obs=5) noobs;
run;
