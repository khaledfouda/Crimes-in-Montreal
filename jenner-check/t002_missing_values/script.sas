/* Adapted from src_sas/Exploratory_Analysis.sas (khaledfouda/Crimes-in-Montreal),
   section "1. Missing Values Analysis". The original reads DataLib.crime_data,
   a permanent SAS dataset built earlier by Read_data.sas from a hardcoded
   Windows path, and rebuilds the counts as PUT()-formatted percent strings
   in the same numeric RETAIN variables used for the counts (a numeric ->
   character type conflict that SAS 9.4 itself rejects at compile time --
   confirmed while running jenner-check; see the accompanying set/ regression
   test). This bundle keeps the author's structure and intent -- count each
   column's missing values, then a percent view of the same counts, via
   PROC TRANSPOSE -- but keeps location/district/Police_Division numeric
   throughout and applies PERCENT7.1 as a display format instead of PUT(),
   so the DATA step compiles under real SAS semantics. Everything downstream
   (the retain/missing() counting loop shape, PROC TRANSPOSE with
   ID TYPE NAME=Variable, PROC PRINT) is unchanged. */

data crime_data;
	length ARRONDIS $40 DIVISION $80;
	informat DATE ddmmyy10.;
	input ARRONDIS $ DIVISION $ LONGITUDE LATITUDE DATE : ddmmyy10.;
	format DATE ddmmyy10.;
	datalines;
Villeray Saint-Michel -73.6267780469 45.5677798130 13/09/2018
NA Ville-Marie-Ouest . . 21/07/2017
NA Ville-Marie-Ouest . . 29/07/2017
Ville-Marie Centre-Sud . . 30/07/2017
Plateau Le-Plateau-Mont-Royal -73.5914572650 45.5167761736 30/07/2017
Ville-Marie Centre-Sud . . 30/07/2017
Montreal-Nord Montreal-Nord -73.6351174956 45.6028733349 01/08/2017
Ville-Marie Centre-Sud . . 01/08/2017
Dorval Dorval -73.7408658383 45.4437936711 01/08/2017
Saint-Laurent Saint-Laurent -73.6859284522 45.5191216465 28/08/2018
Villeray Saint-Michel -73.6297720095 45.5690872825 10/01/2018
Villeray Saint-Michel -73.6297720095 45.5690872825 12/11/2018
Villeray Saint-Michel -73.6297720095 45.5690872825 15/08/2018
Villeray Saint-Michel -73.6297720095 45.5690872825 11/01/2018
Villeray Villeray . . 02/08/2017
Ville-Marie Centre-ville -73.5595217380 45.5170306877 02/08/2017
Ville-Marie Centre-Sud -73.5550997957 45.5218477274 03/08/2017
Mercier Mercier-Hochelaga -73.5332463779 45.5959485882 04/08/2017
Ville-Marie Centre-Sud . . 05/08/2017
Ville-Marie Centre-Sud . . 05/08/2017
;
run;

data missing_table(keep=type location district Police_Division);
	length type $15.;
	set crime_data nobs=n end=eof;
	call symput('N',n); /* we will make use of this macro variable later */

	retain location 0 district 0 Police_Division 0 ;
	if missing(LONGITUDE)  then Location + 1;
	if missing(ARRONDIS)  then district + 1;
	if missing(DIVISION)  then Police_Division + 1;

	if eof then do;
		type = 'Count';
		output; /*output number of missing values*/
		type='Percent';
		output; /*output the same counts; Percent row is display-formatted below*/
	end;
run;
PROC TRANSPOSE DATA=missing_table out=missing_table name=Variable;
	ID TYPE;
run;

data missing_table;
	set missing_table;
	Percent = Percent / &N;
run;

title 'Montreal Crime Study - Exploratory Analysis - Missing Values Analysis';
proc print data=missing_table noobs;
	format Percent percent7.1 Count comma.;
run;
