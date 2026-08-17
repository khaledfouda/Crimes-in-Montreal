/* Adapted from src_sas/Exploratory_Analysis.sas (khaledfouda/Crimes-in-Montreal),
   section "plot 3 - Evolution of crimes over time by category". The original
   reads DataLib.crime_data, a permanent SAS dataset built earlier by
   Read_data.sas from a hardcoded Windows path. This bundle rebuilds an
   equivalent crime_data with an inline DATALINES sample of year x category
   counts, so the PROC FREQ / PROC SORT / year-over-year percent-change DATA
   step (using LAG and BY-group FIRST.) / PROC SGPLOT sequence below runs
   exactly as the author wrote it. */

data crime_data;
	length category $25;
	informat date yymmdd10.;
	format date yymmdd10.;
	input category $ date : yymmdd10. @@;
	datalines;
Auto_theft 2018-01-05 Auto_theft 2018-03-11 Auto_theft 2018-06-20 Auto_theft 2019-01-09
Auto_theft 2019-04-14 Auto_theft 2019-08-02 Auto_theft 2020-02-17 Auto_theft 2020-05-25
Mischief 2018-02-02 Mischief 2018-05-19 Mischief 2018-09-30 Mischief 2019-01-21
Mischief 2019-06-08 Mischief 2020-03-03 Mischief 2020-07-14
Fatal_Crime 2018-01-11 Fatal_Crime 2019-02-08 Fatal_Crime 2019-09-19 Fatal_Crime 2020-04-27
;
run;

data crime_data;
	set crime_data;
	year = year(date);
run;

proc freq data=crime_data noprint;
	where year ne 2021; /*skip 2021 since it's not complete*/
	tables year * category / nopercent nocum norow nocol list out=temp1;
run;

proc sort data=temp1 out=temp1;
	by category year;
run;

data temp1;
	/*We add one more column to the data that has the change in percentage from the year before*/
	set temp1;
	by category;
	prv_count = lag(count);
	if first.category or count eq prv_count then /*If there is no change or it's the first year*/
		change = .;
	else change = (count-prv_count)/prv_count;
	if abs(change) le .13 then change=.; /*Drop the change that is less than 13% (so we can print only relevant change)*/
	pos_change = change; /*keep track of positive and negetive changes so we give them different colors on graph*/
	neg_change = change;
	if pos_change lt 0 then pos_change = .;
	if neg_change gt 0 then neg_change = .;
	format change pos_change neg_change percentn8.1;
	drop prv_count;
run;

proc print data=temp1 noobs;
run;

proc sgplot data=temp1 noautolegend;
	title 'The evolution of crime total over time';
	title3 'Broken by category and summed over years';
	footnote 'Only significant changes of over 13% are labeled';
	footnote3 "Sample bundle data (subset of categories/years)";
	series x=year y=count / group=category  lineattrs=(thickness=2) transparency=.2  lineattrs=(pattern=Solid)
	datalabel=pos_change datalabelattrs=(color=RED weight=bold size=10) datalabelpos=top
		curvelabel curvelabelloc=outside curvelabelpos=end curvelabelattrs=(weight=BOLD);
	series x=year y=count / group=category datalabel=neg_change transparency=.2 lineattrs=(pattern=Solid)
		datalabelattrs=(color=GREEN weight=bold size=10) datalabelpos=top;
	scatter x=year y=count / group=category  markerattrs=(symbol=SquareFilled) transparency=.2;
	yaxis label='total' labelattrs=(size=12);
	xaxis label='Time (2018 to 2020)' labelattrs=(size=12);
run;
